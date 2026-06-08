create table if not exists public.app_user_profiles (
  id uuid primary key default gen_random_uuid(),
  auth_user_id uuid unique references auth.users(id) on delete cascade,
  email text unique not null,
  full_name text not null,
  role text not null check (role in ('student', 'teacher')),
  class_name text not null,
  roll_no text,
  subject text,
  parent_mobile text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.app_user_profiles
  add column if not exists parent_mobile text;

create index if not exists app_user_profiles_full_name_lower_idx
  on public.app_user_profiles (lower(full_name));

alter table public.app_user_profiles enable row level security;

drop policy if exists "Users can read their own app profile" on public.app_user_profiles;
create policy "Users can read their own app profile"
  on public.app_user_profiles
  for select
  using (auth.uid() = auth_user_id or auth.email() = email);

drop policy if exists "Authenticated users can read classroom profiles" on public.app_user_profiles;
create policy "Authenticated users can read classroom profiles"
  on public.app_user_profiles
  for select
  using (auth.role() = 'authenticated');

drop policy if exists "Users can insert their own app profile" on public.app_user_profiles;
create policy "Users can insert their own app profile"
  on public.app_user_profiles
  for insert
  with check (auth.uid() = auth_user_id or auth.email() = email);

drop policy if exists "Users can update their own app profile" on public.app_user_profiles;
create policy "Users can update their own app profile"
  on public.app_user_profiles
  for update
  using (auth.uid() = auth_user_id or auth.email() = email)
  with check (auth.uid() = auth_user_id or auth.email() = email);
