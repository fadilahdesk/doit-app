-- DŌIT multi-user data table
-- Run this in Supabase Dashboard > SQL Editor.

create table if not exists public.user_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb check (jsonb_typeof(payload) = 'object'),
  updated_at timestamptz not null default now()
);

alter table public.user_data enable row level security;

-- Each authenticated user can only read and change their own row.
drop policy if exists "Users can read their own DŌIT data" on public.user_data;
create policy "Users can read their own DŌIT data"
on public.user_data for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can insert their own DŌIT data" on public.user_data;
create policy "Users can insert their own DŌIT data"
on public.user_data for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Users can update their own DŌIT data" on public.user_data;
create policy "Users can update their own DŌIT data"
on public.user_data for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

grant select, insert, update on public.user_data to authenticated;
revoke all on public.user_data from anon;
