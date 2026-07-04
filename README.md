# AAS Community

A private, verify-to-enter web app for alumni, faculty, and staff of the
(now-closed) Anglo-American School of Moscow. Members are called "Penguins."

**Once a Penguin, Always a Penguin.**

The full specification lives in `AAS-Community-Technical-Brief.md` (source of
truth for all product and schema decisions).

## Non-negotiable constraints

This is not a normal social app. Some members live in or travel to Russia,
where the school is designated a "foreign agent," and are exposed to real
personal risk. Every feature must uphold:

1. **Privacy enforced at the database layer** — Postgres Row-Level Security,
   not just app-code checks. Assume the client is hostile.
2. **Verification gates everything** — no directory, archive, map, or chat
   data is readable until `verification_status = 'verified'`.
3. **City-level location only** — never street addresses or precise
   coordinates.
4. **Default-private, never public** — the whole app sits behind auth; nothing
   is indexable (see `src/app/robots.ts` and the `X-Robots-Tag` header in
   `next.config.ts`).
5. **Two visibility rings** on shareable content: `friends`,
   `verified_members`, `hidden` — enforced via RLS.
6. **Message requests gate first contact.**
7. **Archive tagging opt-out** honored retroactively and prospectively.
8. **Data residency outside Russia** — Supabase project and Vercel deploy in
   EU (Frankfurt) or US regions only.
9. **Conventional, secure auth** — Supabase Auth; no custom crypto or session
   handling.

## Stack

- [Next.js](https://nextjs.org) (App Router) + TypeScript, mobile-responsive
- [Supabase](https://supabase.com) — Postgres, Auth, Storage, Realtime
- Tailwind CSS
- Vercel (EU/US region) for deploy

## Getting started

```bash
npm install
cp .env.example .env.local   # fill in your Supabase project values
npm run dev                  # http://localhost:3000
```

### Local Supabase (requires Docker)

```bash
npm run db:start     # boots the local Supabase stack, applies migrations
npm run db:stop
```

`npm run db:start` prints the local API URL and anon key — put those in
`.env.local`. `GET /api/health` returns `{"ok":true}` once the app can reach
the database.

### Migrations

- `npm run db:new-migration <name>` — create `supabase/migrations/<ts>_<name>.sql`
- `npm run db:migrate` — apply pending migrations to the local stack
- `npm run db:reset` — recreate the local database from all migrations
- `npm run db:verify` — apply every migration to a throwaway local PostgreSQL
  cluster (no Docker or Supabase needed; used in restricted CI environments)

### Checks

```bash
npm run typecheck
npm run lint
npm run build
```

## Milestones

Phase 1 (in order): M0 setup → M1 data model + RLS → M2 auth → M3
verification → M4 profiles → M5 directory → M6 map → M7 archive → M8 chat.
Phase 2 (reunions, feed, professional layer, PTO store) is deliberately gated
until Phase 1 is reviewed and the member count is real.
