-- The Peach Barn, 12-week program: its own table, beside the old one.
-- Adds one table. It does not change or read anything in public.logs. Safe to run twice.
-- Needs public.is_trainer() from ../schema.sql.

create table if not exists public.logs12 (
  user_id uuid primary key references auth.users(id) on delete cascade,
  json jsonb not null default '{}'::jsonb,
  updated_at bigint not null default 0,
  saved_at timestamptz not null default now()
);

alter table public.logs12 enable row level security;
revoke all on public.logs12 from anon;
grant select, insert, update on public.logs12 to authenticated;

drop policy if exists "logs12: own or trainer read" on public.logs12;
create policy "logs12: own or trainer read" on public.logs12
  for select to authenticated using (user_id = auth.uid() or public.is_trainer());
drop policy if exists "logs12: own or trainer write" on public.logs12;
create policy "logs12: own or trainer write" on public.logs12
  for insert to authenticated with check (user_id = auth.uid() or public.is_trainer());
drop policy if exists "logs12: own or trainer update" on public.logs12;
create policy "logs12: own or trainer update" on public.logs12
  for update to authenticated using (user_id = auth.uid() or public.is_trainer())
  with check (user_id = auth.uid() or public.is_trainer());
-- nobody deletes through the app
