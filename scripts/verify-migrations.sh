#!/usr/bin/env bash
# Applies every migration in supabase/migrations to a throwaway local
# PostgreSQL cluster, in order, failing on the first error.
#
# This is the no-Docker fallback for environments where `supabase start`
# can't run (CI sandboxes, restricted networks). It shims the handful of
# Supabase-managed objects migrations may reference (extensions schema,
# anon/authenticated/service_role roles) so the same SQL applies cleanly
# both here and on a real Supabase project.
set -euo pipefail

cd "$(dirname "$0")/.."

# initdb/postgres refuse to run as root; drop to the postgres system user.
if [ "$(id -u)" = "0" ] && id postgres >/dev/null 2>&1; then
  exec su -s /bin/bash postgres -c "bash '$PWD/scripts/verify-migrations.sh'"
fi

PGBIN="${PGBIN:-$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | sort -V | tail -1)}"
if [ -z "$PGBIN" ] || [ ! -x "$PGBIN/initdb" ]; then
  echo "error: PostgreSQL server binaries not found (set PGBIN)" >&2
  exit 1
fi

WORKDIR="$(mktemp -d)"
PORT="${VERIFY_PG_PORT:-54329}"

cleanup() {
  "$PGBIN/pg_ctl" -D "$WORKDIR/data" stop -m immediate >/dev/null 2>&1 || true
  rm -rf "$WORKDIR"
}
trap cleanup EXIT

"$PGBIN/initdb" -D "$WORKDIR/data" -U postgres --auth=trust >/dev/null
"$PGBIN/pg_ctl" -D "$WORKDIR/data" \
  -o "-p $PORT -k $WORKDIR -c listen_addresses=''" \
  -l "$WORKDIR/pg.log" start >/dev/null

export PGHOST="$WORKDIR" PGPORT="$PORT" PGUSER=postgres PGDATABASE=postgres

# Shim Supabase-managed objects so migrations written for Supabase apply
# on a plain cluster.
psql -v ON_ERROR_STOP=1 -q <<'SQL'
create schema if not exists extensions;
do $$
begin
  if not exists (select from pg_roles where rolname = 'anon') then
    create role anon nologin;
  end if;
  if not exists (select from pg_roles where rolname = 'authenticated') then
    create role authenticated nologin;
  end if;
  if not exists (select from pg_roles where rolname = 'service_role') then
    create role service_role nologin;
  end if;
end $$;
SQL

shopt -s nullglob
migrations=(supabase/migrations/*.sql)
if [ ${#migrations[@]} -eq 0 ]; then
  echo "error: no migrations found in supabase/migrations" >&2
  exit 1
fi

for f in "${migrations[@]}"; do
  echo "applying $(basename "$f")"
  psql -v ON_ERROR_STOP=1 -q -f "$f"
done

result="$(psql -tA -c 'select public.ping()')"
if [ "$result" != "pong" ]; then
  echo "error: ping() returned '$result', expected 'pong'" >&2
  exit 1
fi

echo "OK: ${#migrations[@]} migration(s) applied cleanly; ping() = pong"
