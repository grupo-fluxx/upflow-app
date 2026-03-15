-- Phase 1 (AGENTS.md) — Initial schema + RLS
-- Generated for Supabase Postgres

begin;

-- Extensions
create extension if not exists pgcrypto;

-- Helper: updated_at trigger
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- PROFILES
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text,
  email text,
  avatar_url text,
  primary_goal text,
  life_context text[],
  meditation_experience text,
  preferred_time text,
  session_duration int,
  notification_time time,
  notification_enabled boolean not null default true,
  subscription_status text not null default 'trial',
  onboarding_completed boolean not null default false,
  consent_accepted_at timestamptz,
  terms_version text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

do $$
begin
  if not exists (
    select 1 from pg_trigger where tgname = 'trg_profiles_set_updated_at'
  ) then
    create trigger trg_profiles_set_updated_at
    before update on public.profiles
    for each row execute function public.set_updated_at();
  end if;
end;
$$;

-- SESSIONS (public catalog)
create table if not exists public.sessions (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  narrator text,
  audio_url text,
  thumbnail_url text,
  duration_seconds int not null,
  type text not null, -- meditation/sleep/ambient/micro
  category text,
  tags text[] not null default '{}',
  difficulty text,
  is_standalone boolean not null default true,
  play_count bigint not null default 0,
  science_note text,
  created_at timestamptz not null default now()
);

create index if not exists idx_sessions_type on public.sessions(type);
create index if not exists idx_sessions_category on public.sessions(category);
create index if not exists idx_sessions_duration on public.sessions(duration_seconds);

-- PROGRAMS (public catalog)
create table if not exists public.programs (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text,
  description text,
  thumbnail_url text,
  cover_url text,
  author_name text,
  author_bio text,
  author_avatar_url text,
  category text,
  duration_days int not null default 21,
  total_sessions int,
  difficulty text,
  tags text[] not null default '{}',
  access_type text not null default 'subscription', -- subscription/paid
  price int,
  hotmart_product_id text,
  is_featured boolean not null default false,
  sort_order int not null default 0,
  science_note text,
  method_pillar text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_programs_category on public.programs(category);
create index if not exists idx_programs_access_type on public.programs(access_type);


do $$
begin
  if not exists (
    select 1 from pg_trigger where tgname = 'trg_programs_set_updated_at'
  ) then
    create trigger trg_programs_set_updated_at
    before update on public.programs
    for each row execute function public.set_updated_at();
  end if;
end;
$$;

-- PROGRAM_SESSIONS (public)
create table if not exists public.program_sessions (
  id uuid primary key default gen_random_uuid(),
  program_id uuid not null references public.programs(id) on delete cascade,
  session_id uuid not null references public.sessions(id) on delete cascade,
  day_number int not null,
  sort_order int not null default 0,
  is_bonus boolean not null default false,
  unique (program_id, day_number, sort_order)
);

create index if not exists idx_program_sessions_program_day on public.program_sessions(program_id, day_number);

-- USER_PROGRAMS
create table if not exists public.user_programs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  program_id uuid not null references public.programs(id) on delete cascade,
  started_at timestamptz,
  completed_at timestamptz,
  current_day int not null default 1,
  status text not null default 'active', -- active/completed/abandoned
  purchased_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, program_id)
);

create index if not exists idx_user_programs_user on public.user_programs(user_id);

do $$
begin
  if not exists (
    select 1 from pg_trigger where tgname = 'trg_user_programs_set_updated_at'
  ) then
    create trigger trg_user_programs_set_updated_at
    before update on public.user_programs
    for each row execute function public.set_updated_at();
  end if;
end;
$$;

-- USER_PLANS
create table if not exists public.user_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  plan_type text not null default '21-day',
  sessions_order jsonb not null default '[]'::jsonb,
  current_day int not null default 1,
  started_at timestamptz,
  completed_at timestamptz,
  status text not null default 'active', -- active/completed/abandoned
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, plan_type)
);

create index if not exists idx_user_plans_user on public.user_plans(user_id);

do $$
begin
  if not exists (
    select 1 from pg_trigger where tgname = 'trg_user_plans_set_updated_at'
  ) then
    create trigger trg_user_plans_set_updated_at
    before update on public.user_plans
    for each row execute function public.set_updated_at();
  end if;
end;
$$;

-- SESSION_LOGS
create table if not exists public.session_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  session_id uuid not null references public.sessions(id) on delete restrict,
  program_id uuid references public.programs(id) on delete set null,
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  duration_played int not null default 0,
  mood_after int check (mood_after between 1 and 5),
  completed boolean not null default false,
  progress_seconds int not null default 0,
  source text,
  created_at timestamptz not null default now()
);

create index if not exists idx_session_logs_user_created on public.session_logs(user_id, created_at desc);
create index if not exists idx_session_logs_session on public.session_logs(session_id);

-- STREAKS
create table if not exists public.streaks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.profiles(id) on delete cascade,
  current_streak int not null default 0,
  longest_streak int not null default 0,
  last_session_date date,
  updated_at timestamptz not null default now()
);

-- SLEEP_LOGS
create table if not exists public.sleep_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  sleep_time timestamptz,
  wake_time timestamptz,
  quality int check (quality between 1 and 5),
  date date not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_sleep_logs_user_date on public.sleep_logs(user_id, date desc);

-- ACHIEVEMENTS (public catalog)
create table if not exists public.achievements (
  id uuid primary key default gen_random_uuid(),
  key text not null unique,
  title text not null,
  description text,
  emoji text,
  criteria_type text not null, -- e.g. sessions_completed, streak
  criteria_value int not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);


do $$
begin
  if not exists (
    select 1 from pg_trigger where tgname = 'trg_achievements_set_updated_at'
  ) then
    create trigger trg_achievements_set_updated_at
    before update on public.achievements
    for each row execute function public.set_updated_at();
  end if;
end;
$$;

-- USER_ACHIEVEMENTS
create table if not exists public.user_achievements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  achievement_id uuid not null references public.achievements(id) on delete cascade,
  unlocked_at timestamptz not null default now(),
  unique (user_id, achievement_id)
);

create index if not exists idx_user_achievements_user on public.user_achievements(user_id);

-- PROGRAM_REVIEWS
create table if not exists public.program_reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  program_id uuid not null references public.programs(id) on delete cascade,
  rating int not null check (rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now()
);

create index if not exists idx_program_reviews_program on public.program_reviews(program_id, created_at desc);

-- PRODUCTS
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  image_url text,
  external_url text,
  price text,
  category text,
  trigger_contexts text[] not null default '{}',
  is_active boolean not null default true,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_products_active_sort on public.products(is_active, sort_order);

do $$
begin
  if not exists (
    select 1 from pg_trigger where tgname = 'trg_products_set_updated_at'
  ) then
    create trigger trg_products_set_updated_at
    before update on public.products
    for each row execute function public.set_updated_at();
  end if;
end;
$$;

-- PRODUCT_IMPRESSIONS
create table if not exists public.product_impressions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  context text not null,
  shown_at timestamptz not null default now(),
  clicked_at timestamptz,
  dismissed_at timestamptz
);

create index if not exists idx_product_impressions_user_shown on public.product_impressions(user_id, shown_at desc);

-- RLS
alter table public.profiles enable row level security;
alter table public.user_programs enable row level security;
alter table public.user_plans enable row level security;
alter table public.session_logs enable row level security;
alter table public.streaks enable row level security;
alter table public.sleep_logs enable row level security;
alter table public.user_achievements enable row level security;
alter table public.program_reviews enable row level security;
alter table public.product_impressions enable row level security;

-- Public read tables
alter table public.sessions enable row level security;
alter table public.programs enable row level security;
alter table public.program_sessions enable row level security;
alter table public.achievements enable row level security;
alter table public.products enable row level security;

-- PROFILES policies
create policy "profiles_select_own" on public.profiles
for select using (auth.uid() = id);

create policy "profiles_insert_own" on public.profiles
for insert with check (auth.uid() = id);

create policy "profiles_update_own" on public.profiles
for update using (auth.uid() = id) with check (auth.uid() = id);

-- USER_* tables policies
create policy "user_programs_crud_own" on public.user_programs
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "user_plans_crud_own" on public.user_plans
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "session_logs_crud_own" on public.session_logs
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "streaks_crud_own" on public.streaks
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "sleep_logs_crud_own" on public.sleep_logs
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "user_achievements_crud_own" on public.user_achievements
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "product_impressions_crud_own" on public.product_impressions
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- PROGRAM_REVIEWS policies: public select, insert own (constraint enforced in later migration via trigger/function)
create policy "program_reviews_select_public" on public.program_reviews
for select using (true);

create policy "program_reviews_insert_own" on public.program_reviews
for insert with check (auth.uid() = user_id);

-- Public catalog tables: allow SELECT for all
create policy "sessions_select_public" on public.sessions
for select using (true);

create policy "programs_select_public" on public.programs
for select using (true);

create policy "program_sessions_select_public" on public.program_sessions
for select using (true);

create policy "achievements_select_public" on public.achievements
for select using (true);

create policy "products_select_public" on public.products
for select using (true);

commit;
