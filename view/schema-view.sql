-- Thrive By Blake, view-only copy: who may look at whose 12-week log.
-- Adds one table and one read rule. It changes no saved workout, no existing rule, and nothing in public.logs or public.profiles.
-- Safe to run twice. Undo is at the bottom.

create table if not exists public.log_viewers (
  viewer_id uuid not null references auth.users(id) on delete cascade,
  owner_id  uuid not null references auth.users(id) on delete cascade,
  added_at  timestamptz not null default now(),
  primary key (viewer_id),              -- one log per viewer
  check (viewer_id <> owner_id)
);

alter table public.log_viewers enable row level security;
-- The app can only read this list. Adding or removing a viewer is done in the database, so nobody can add themselves, trainers included.
revoke all on public.log_viewers from public, anon, authenticated;
grant select on public.log_viewers to authenticated;

drop policy if exists "log_viewers: see your own line" on public.log_viewers;
create policy "log_viewers: see your own line" on public.log_viewers
  for select to authenticated using (viewer_id = (select auth.uid()));

-- Read only. There is no viewer rule for insert, update or delete, so the database refuses those.
drop policy if exists "logs12: viewer read" on public.logs12;
create policy "logs12: viewer read" on public.logs12
  for select to authenticated using (
    exists (select 1 from public.log_viewers v
            where v.viewer_id = (select auth.uid()) and v.owner_id = logs12.user_id));

-- Undo:
--   drop policy if exists "logs12: viewer read" on public.logs12;
--   drop table if exists public.log_viewers;
