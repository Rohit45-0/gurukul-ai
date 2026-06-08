-- Link timetable periods to teacher profiles and make admin-managed profiles reliable.

alter table public.class_timetable_periods
  add column if not exists teacher_email text not null default '';

create index if not exists class_timetable_periods_teacher_email_idx
  on public.class_timetable_periods (teacher_email);

update public.class_timetable_periods period
set teacher_email = profile.email
from public.app_user_profiles profile
where period.teacher_email = ''
  and lower(period.teacher_name) = lower(profile.full_name)
  and profile.role = 'teacher';

create or replace function public.current_app_user_is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.app_user_profiles profile
    where profile.auth_user_id = auth.uid()
      and profile.role = 'admin'
  );
$$;

grant execute on function public.current_app_user_is_admin() to authenticated;

drop policy if exists "Admins can manage app profiles" on public.app_user_profiles;
create policy "Admins can manage app profiles"
  on public.app_user_profiles
  for all
  using (public.current_app_user_is_admin())
  with check (public.current_app_user_is_admin());

drop policy if exists "Admins can manage class teacher assignments" on public.class_teacher_assignments;
create policy "Admins can manage class teacher assignments"
  on public.class_teacher_assignments
  for all
  using (public.current_app_user_is_admin())
  with check (public.current_app_user_is_admin());

drop policy if exists "Admins can manage class timetable periods" on public.class_timetable_periods;
create policy "Admins can manage class timetable periods"
  on public.class_timetable_periods
  for all
  using (public.current_app_user_is_admin())
  with check (public.current_app_user_is_admin());
