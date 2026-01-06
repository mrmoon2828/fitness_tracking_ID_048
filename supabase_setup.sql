-- Supabase table setup for Fitness Tracking app
-- Run in Supabase SQL editor (Database > SQL Editor)

-- Enable pgcrypto extension for gen_random_uuid()
create extension if not exists "pgcrypto";

-- Workouts table
create table if not exists workouts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) not null,
  name text,
  duration text,
  notes text,
  date text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Todos table
create table if not exists todos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) not null,
  task text,
  is_completed boolean default false,
  date text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Moods table (one mood per user per date)
create table if not exists moods (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) not null,
  mood text,
  date text,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique(user_id, date)
);

-- Water table (one record per user per date)
create table if not exists water (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) not null,
  glasses integer,
  goal integer,
  date text,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique(user_id, date)
);

-- Steps table (one record per user per date)
create table if not exists steps (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) not null,
  steps integer,
  goal integer,
  date text,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique(user_id, date)
);

-- Realtime & RLS: enable row level security and add policies
alter table workouts enable row level security;
create policy "workouts_select" on workouts
  for select using (auth.role() = 'authenticated' and user_id = auth.uid());
create policy "workouts_modify" on workouts
  for insert, update, delete using (auth.role() = 'authenticated' and user_id = auth.uid()) with check (user_id = auth.uid());

alter table todos enable row level security;
create policy "todos_select" on todos
  for select using (auth.role() = 'authenticated' and user_id = auth.uid());
create policy "todos_modify" on todos
  for insert, update, delete using (auth.role() = 'authenticated' and user_id = auth.uid()) with check (user_id = auth.uid());

alter table moods enable row level security;
create policy "moods_select" on moods
  for select using (auth.role() = 'authenticated' and user_id = auth.uid());
create policy "moods_modify" on moods
  for insert, update, delete using (auth.role() = 'authenticated' and user_id = auth.uid()) with check (user_id = auth.uid());

alter table water enable row level security;
create policy "water_select" on water
  for select using (auth.role() = 'authenticated' and user_id = auth.uid());
create policy "water_modify" on water
  for insert, update, delete using (auth.role() = 'authenticated' and user_id = auth.uid()) with check (user_id = auth.uid());

alter table steps enable row level security;
create policy "steps_select" on steps
  for select using (auth.role() = 'authenticated' and user_id = auth.uid());
create policy "steps_modify" on steps
  for insert, update, delete using (auth.role() = 'authenticated' and user_id = auth.uid()) with check (user_id = auth.uid());

-- Indexes
create index if not exists idx_workouts_user_date on workouts (user_id, date);
create index if not exists idx_todos_user_date on todos (user_id, date);
create index if not exists idx_moods_user_date on moods (user_id, date);
create index if not exists idx_water_user_date on water (user_id, date);
create index if not exists idx_steps_user_date on steps (user_id, date);

-- Note: Adjust policies if you need public access for certain reads. These policies restrict access to the authenticated owner only.
