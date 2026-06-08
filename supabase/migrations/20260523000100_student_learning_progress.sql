-- Student read-and-repeat progress, streaks, badges, and attempt history.

create table if not exists public.student_learning_progress (
  email text primary key references public.app_user_profiles(email) on delete cascade,
  streak_count integer not null default 0,
  best_score numeric not null default 0,
  total_attempts integer not null default 0,
  xp_points integer not null default 0,
  last_practiced_on date,
  badges jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.student_learning_attempts (
  id uuid primary key default gen_random_uuid(),
  email text not null references public.app_user_profiles(email) on delete cascade,
  prompt_id text not null,
  prompt_text text not null,
  transcript text not null,
  score numeric not null default 0,
  feedback text,
  practiced_on date not null default current_date,
  created_at timestamptz not null default now()
);

create index if not exists student_learning_attempts_email_date_idx
  on public.student_learning_attempts (email, practiced_on desc);

alter table public.student_learning_progress enable row level security;
alter table public.student_learning_attempts enable row level security;

drop policy if exists "Students can read own learning progress" on public.student_learning_progress;
create policy "Students can read own learning progress"
  on public.student_learning_progress
  for select
  using (auth.email() = email);

drop policy if exists "Students can insert own learning progress" on public.student_learning_progress;
create policy "Students can insert own learning progress"
  on public.student_learning_progress
  for insert
  with check (auth.email() = email);

drop policy if exists "Students can update own learning progress" on public.student_learning_progress;
create policy "Students can update own learning progress"
  on public.student_learning_progress
  for update
  using (auth.email() = email)
  with check (auth.email() = email);

drop policy if exists "Students can read own learning attempts" on public.student_learning_attempts;
create policy "Students can read own learning attempts"
  on public.student_learning_attempts
  for select
  using (auth.email() = email);

drop policy if exists "Students can insert own learning attempts" on public.student_learning_attempts;
create policy "Students can insert own learning attempts"
  on public.student_learning_attempts
  for insert
  with check (auth.email() = email);

drop policy if exists "Teachers and admins can read learning attempts" on public.student_learning_attempts;
create policy "Teachers and admins can read learning attempts"
  on public.student_learning_attempts
  for select
  using (
    exists (
      select 1
      from public.app_user_profiles viewer
      where viewer.auth_user_id = auth.uid()
        and viewer.role in ('teacher', 'admin')
    )
  );
