-- Admin console support: admin profiles, class teacher assignments, and timetables.

alter table public.app_user_profiles
  drop constraint if exists app_user_profiles_role_check;

alter table public.app_user_profiles
  add constraint app_user_profiles_role_check
  check (role in ('admin', 'student', 'teacher'));

create table if not exists public.class_teacher_assignments (
  id uuid primary key default gen_random_uuid(),
  class_name text not null unique,
  teacher_name text not null,
  teacher_email text not null,
  subject text not null default 'General',
  updated_by text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.class_timetable_periods (
  id uuid primary key default gen_random_uuid(),
  class_name text not null,
  day_index integer not null check (day_index between 0 and 5),
  period_number integer not null check (period_number between 1 and 12),
  subject text not null,
  teacher_name text not null,
  starts_at text not null,
  ends_at text not null,
  room text not null default '',
  updated_by text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (class_name, day_index, period_number)
);

create index if not exists class_teacher_assignments_class_name_idx
  on public.class_teacher_assignments (class_name);

create index if not exists class_timetable_periods_class_day_idx
  on public.class_timetable_periods (class_name, day_index, period_number);

alter table public.class_teacher_assignments enable row level security;
alter table public.class_timetable_periods enable row level security;

drop policy if exists "Admins can manage app profiles" on public.app_user_profiles;
create policy "Admins can manage app profiles"
  on public.app_user_profiles
  for all
  using (
    exists (
      select 1
      from public.app_user_profiles admin_profile
      where admin_profile.auth_user_id = auth.uid()
        and admin_profile.role = 'admin'
    )
  )
  with check (
    exists (
      select 1
      from public.app_user_profiles admin_profile
      where admin_profile.auth_user_id = auth.uid()
        and admin_profile.role = 'admin'
    )
  );

drop policy if exists "Authenticated users can read class teacher assignments" on public.class_teacher_assignments;
create policy "Authenticated users can read class teacher assignments"
  on public.class_teacher_assignments
  for select
  using (auth.role() = 'authenticated');

drop policy if exists "Admins can manage class teacher assignments" on public.class_teacher_assignments;
create policy "Admins can manage class teacher assignments"
  on public.class_teacher_assignments
  for all
  using (
    exists (
      select 1
      from public.app_user_profiles admin_profile
      where admin_profile.auth_user_id = auth.uid()
        and admin_profile.role = 'admin'
    )
  )
  with check (
    exists (
      select 1
      from public.app_user_profiles admin_profile
      where admin_profile.auth_user_id = auth.uid()
        and admin_profile.role = 'admin'
    )
  );

drop policy if exists "Authenticated users can read class timetable periods" on public.class_timetable_periods;
create policy "Authenticated users can read class timetable periods"
  on public.class_timetable_periods
  for select
  using (auth.role() = 'authenticated');

drop policy if exists "Admins can manage class timetable periods" on public.class_timetable_periods;
create policy "Admins can manage class timetable periods"
  on public.class_timetable_periods
  for all
  using (
    exists (
      select 1
      from public.app_user_profiles admin_profile
      where admin_profile.auth_user_id = auth.uid()
        and admin_profile.role = 'admin'
    )
  )
  with check (
    exists (
      select 1
      from public.app_user_profiles admin_profile
      where admin_profile.auth_user_id = auth.uid()
        and admin_profile.role = 'admin'
    )
  );
