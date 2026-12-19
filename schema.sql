-- GORSKI VUCI UB: početna Supabase šema
-- Pokrenuti u Supabase Dashboard > SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role text not null default 'athlete' check (role in ('admin','athlete')),
  created_at timestamptz not null default now()
);

create table if not exists public.workouts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  training_date date not null,
  duration_minutes integer check (duration_minutes is null or duration_minutes > 0),
  description text,
  status text not null default 'planiran' check (status in ('planiran','odrzan','otkazan')),
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.training_logs (
  id uuid primary key default gen_random_uuid(),
  athlete_id uuid not null references public.profiles(id) on delete cascade,
  workout_id uuid references public.workouts(id) on delete set null,
  entry_text text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.attendance (
  id uuid primary key default gen_random_uuid(),
  workout_id uuid not null references public.workouts(id) on delete cascade,
  athlete_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'prisutan' check (status in ('prisutan','odsutan','opravdano')),
  recorded_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  unique(workout_id, athlete_id)
);

create table if not exists public.athlete_metrics (
  id uuid primary key default gen_random_uuid(),
  athlete_id uuid not null references public.profiles(id) on delete cascade,
  measured_on date not null default current_date,
  body_weight numeric(5,2),
  metric_name text not null,
  metric_value numeric(10,2),
  unit text,
  notes text,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean language sql stable security definer
set search_path = public
as $$ select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin'); $$;

alter table public.profiles enable row level security;
alter table public.workouts enable row level security;
alter table public.training_logs enable row level security;
alter table public.attendance enable row level security;
alter table public.athlete_metrics enable row level security;

-- Profili: trener vidi sve; takmičar samo svoj profil.
create policy "profiles_select" on public.profiles for select to authenticated
using (id = auth.uid() or public.is_admin());
create policy "profiles_admin_insert" on public.profiles for insert to authenticated
with check (public.is_admin());
create policy "profiles_admin_update" on public.profiles for update to authenticated
using (public.is_admin()) with check (public.is_admin());

-- Treninzi su vidljivi svim prijavljenim članovima; menja ih samo trener.
create policy "workouts_select" on public.workouts for select to authenticated using (true);
create policy "workouts_admin_insert" on public.workouts for insert to authenticated
with check (public.is_admin());
create policy "workouts_admin_update" on public.workouts for update to authenticated
using (public.is_admin()) with check (public.is_admin());
create policy "workouts_admin_delete" on public.workouts for delete to authenticated
using (public.is_admin());

-- Lični dnevnik: član čita i unosi samo svoje zapise; trener može sve da vidi.
create policy "logs_select" on public.training_logs for select to authenticated
using (athlete_id = auth.uid() or public.is_admin());
create policy "logs_insert" on public.training_logs for insert to authenticated
with check (athlete_id = auth.uid() or public.is_admin());
create policy "logs_admin_update" on public.training_logs for update to authenticated
using (public.is_admin()) with check (public.is_admin());
create policy "logs_admin_delete" on public.training_logs for delete to authenticated
using (public.is_admin());

-- Prisustvo: član vidi svoje; trener vidi i menja sve.
create policy "attendance_select" on public.attendance for select to authenticated
using (athlete_id = auth.uid() or public.is_admin());
create policy "attendance_admin_all" on public.attendance for all to authenticated
using (public.is_admin()) with check (public.is_admin());

-- Merenja: član vidi svoja, trener vidi sve; unos sopstvenog merenja je dozvoljen.
create policy "metrics_select" on public.athlete_metrics for select to authenticated
using (athlete_id = auth.uid() or public.is_admin());
create policy "metrics_insert" on public.athlete_metrics for insert to authenticated
with check (athlete_id = auth.uid() or public.is_admin());
create policy "metrics_admin_update" on public.athlete_metrics for update to authenticated
using (public.is_admin()) with check (public.is_admin());
create policy "metrics_admin_delete" on public.athlete_metrics for delete to authenticated
using (public.is_admin());

-- VAŽNO: prvi administratorski profil napraviti tek nakon kreiranja prvog Auth korisnika.
-- U SQL Editor-u zameniti UUID stvarnim ID-em korisnika:
-- insert into public.profiles (id, full_name, role)
-- values ('OVDE-UUID', 'Glavni trener', 'admin');
