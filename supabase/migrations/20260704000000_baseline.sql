-- Baseline migration: extensions and a connectivity probe.
-- The member/attendance_span spine lands in M1.

create extension if not exists "citext" with schema extensions;

-- Zero-data connectivity probe so the app (and CI) can verify that the
-- Supabase connection works end to end. Safe to expose to anon: it returns
-- a constant and touches no tables.
create or replace function public.ping()
returns text
language sql
stable
as $$
  select 'pong'
$$;

grant execute on function public.ping() to anon, authenticated;
