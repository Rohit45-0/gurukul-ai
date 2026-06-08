-- School broadcasts, homework assignments, and MCQ submissions

-- 1. Broadcasts table (teacher sends to students)
CREATE TABLE IF NOT EXISTS public.broadcasts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    teacher_name TEXT NOT NULL DEFAULT 'Teacher',
    teacher_role TEXT NOT NULL DEFAULT 'Class Teacher',
    message TEXT NOT NULL,
    subject TEXT,
    target_class TEXT DEFAULT 'All',
    created_at TIMESTAMPTZ DEFAULT now()
);

-- 2. Homework assignments table (teacher publishes MCQ homework)
CREATE TABLE IF NOT EXISTS public.homework_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    teacher_id TEXT,
    teacher_name TEXT NOT NULL DEFAULT 'Teacher',
    subject TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    class_name TEXT NOT NULL DEFAULT 'Class VIII',
    difficulty TEXT NOT NULL DEFAULT 'Medium',
    total_marks INTEGER NOT NULL DEFAULT 10,
    questions JSONB NOT NULL DEFAULT '[]'::jsonb,
    due_date TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- 3. Homework submissions table (student submits MCQ answers)
CREATE TABLE IF NOT EXISTS public.homework_submissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    homework_id UUID REFERENCES public.homework_assignments(id) ON DELETE CASCADE,
    student_name TEXT NOT NULL DEFAULT 'Student',
    student_id TEXT,
    answers JSONB NOT NULL DEFAULT '{}'::jsonb,
    score INTEGER NOT NULL DEFAULT 0,
    total_marks INTEGER NOT NULL DEFAULT 0,
    percentage NUMERIC(5,2) NOT NULL DEFAULT 0,
    auto_evaluated BOOLEAN NOT NULL DEFAULT true,
    submitted_at TIMESTAMPTZ DEFAULT now()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_broadcasts_created_at ON public.broadcasts(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_homework_assignments_created_at ON public.homework_assignments(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_homework_submissions_homework_id ON public.homework_submissions(homework_id);
CREATE INDEX IF NOT EXISTS idx_homework_submissions_student_id ON public.homework_submissions(student_id);

-- Enable RLS
ALTER TABLE public.broadcasts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.homework_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.homework_submissions ENABLE ROW LEVEL SECURITY;

-- RLS Policies: open access (app uses anon key, no per-user auth for school roles)
DROP POLICY IF EXISTS "open_access_broadcasts" ON public.broadcasts;
CREATE POLICY "open_access_broadcasts" ON public.broadcasts FOR ALL TO public USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "open_access_homework_assignments" ON public.homework_assignments;
CREATE POLICY "open_access_homework_assignments" ON public.homework_assignments FOR ALL TO public USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "open_access_homework_submissions" ON public.homework_submissions;
CREATE POLICY "open_access_homework_submissions" ON public.homework_submissions FOR ALL TO public USING (true) WITH CHECK (true);

-- Sample broadcast data
DO $$
BEGIN
    INSERT INTO public.broadcasts (teacher_name, teacher_role, message, subject, target_class)
    VALUES 
        ('Ms. Patil', 'Class Teacher', 'Please submit your Mathematics homework by tomorrow. Late submissions will not be accepted.', 'Mathematics', 'Std 8 Div A'),
        ('Mr. Kulkarni', 'Science Teacher', 'Unit test on Chapter 3 - Metals and Non-Metals scheduled for next Monday.', 'Science', 'Std 8 Div A'),
        ('School Admin', 'Administration', 'Annual sports day scheduled for 20th of this month. All students must participate.', NULL, 'All')
    ON CONFLICT (id) DO NOTHING;
END $$;
