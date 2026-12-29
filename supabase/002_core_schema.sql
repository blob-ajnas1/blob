-- BLOB core database schema for Supabase (Postgres)
-- Run this in your Supabase Dashboard -> SQL Editor to create the real app
-- tables behind the existing connection check (`001_connection_test.sql`).
--
-- Notes:
-- - All tables have Row Level Security (RLS) enabled.
-- - Users must authenticate via Supabase Auth (phone OTP / anonymous / etc.)
--   before production writes are opened up.
-- - The client currently defaults to Hive (offline-first); wire sync calls
--   into `SupabaseService` once these tables and auth are enabled in your
--   Supabase project.

-- 1. Profiles (extends auth.users or stores app account details)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  phone text unique,
  name text not null default '',
  role text not null default 'buyer',
  subtype text,
  category text not null default 'jobSeeker',
  state_name text,
  district text not null default '',
  city text,
  country text,
  company_name text,
  registration_no text,
  laborer_type text,
  verification_status text not null default 'approved',
  roles text[] not null default array['buyer'],
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "profiles readable by signed-in users"
  on public.profiles for select to authenticated using (true);

create policy "users manage own profile"
  on public.profiles for all to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- 2. Marketplace listings (crops sold to buyers / exporters)
create table if not exists public.listings (
  id text primary key,
  owner_id uuid references public.profiles(id) on delete set null,
  channel text not null default 'toBuyers',
  crop_name text not null,
  quantity_quintal numeric not null default 0,
  price_per_quintal_paise bigint not null default 0,
  district text not null default '',
  state_name text,
  description text,
  status text not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.listings enable row level security;

create policy "listings readable by everyone"
  on public.listings for select to anon, authenticated using (true);

create policy "owners manage own listings"
  on public.listings for all to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

-- 3. Jobs & labour applications
create table if not exists public.jobs (
  id text primary key,
  poster_id uuid references public.profiles(id) on delete set null,
  title text not null,
  description text,
  district text not null default '',
  wage_paise bigint not null default 0,
  workers_needed int not null default 1,
  status text not null default 'open',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.jobs enable row level security;

create policy "jobs readable by everyone"
  on public.jobs for select to anon, authenticated using (true);

create policy "posters manage own jobs"
  on public.jobs for all to authenticated
  using (auth.uid() = poster_id)
  with check (auth.uid() = poster_id);

create table if not exists public.job_applications (
  id text primary key,
  job_id text not null references public.jobs(id) on delete cascade,
  laborer_id uuid references public.profiles(id) on delete cascade,
  status text not null default 'pending',
  note text,
  created_at timestamptz not null default now()
);

alter table public.job_applications enable row level security;

create policy "applicants and posters read applications"
  on public.job_applications for select to authenticated
  using (
    auth.uid() = laborer_id
    or auth.uid() = (select poster_id from public.jobs where id = job_id)
  );

create policy "laborers create own applications"
  on public.job_applications for insert to authenticated
  with check (auth.uid() = laborer_id);

-- 4. Student profiles & daily learning progress
create table if not exists public.student_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  current_class text,
  school_name text,
  goal text,
  updated_at timestamptz not null default now()
);

alter table public.student_profiles enable row level security;

create policy "students manage own student profile"
  on public.student_profiles for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create table if not exists public.daily_progress (
  id text primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  day_key text not null,
  video_done int not null default 0,
  games_done int not null default 0,
  quiz_done int not null default 0,
  points_earned int not null default 0,
  updated_at timestamptz not null default now(),
  unique (user_id, day_key)
);

alter table public.daily_progress enable row level security;

create policy "students manage own progress"
  on public.daily_progress for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 5. Safe aggregate learner counts (public RPC; exposes no personal info)
create or replace function public.get_learner_counts()
returns jsonb
language sql
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'active_today', (
      select count(distinct user_id)
      from public.daily_progress
      where day_key = to_char(now() at time zone 'Asia/Kolkata', 'YYYY-MM-DD')
    ),
    'total_learners', (
      select count(*) from public.student_profiles
    )
  );
$$;

grant execute on function public.get_learner_counts() to anon, authenticated;
