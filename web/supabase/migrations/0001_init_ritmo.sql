-- Ritmo Initial Schema & Row Level Security (RLS)

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  avatar_url text,
  weekly_goal integer not null default 7 check (weekly_goal >= 1 and weekly_goal <= 7),
  theme_preference text not null default 'system' check (theme_preference in ('light', 'dark', 'system')),
  reminder_enabled boolean not null default false,
  reminder_time text not null default '20:00',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.habit_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  entry_date date not null,
  water text,
  coffee text,
  fasting text,
  exercise text,
  sleep text,
  screen_hygiene text,
  mood text,
  notes jsonb not null default '{}'::jsonb,
  points integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint habit_entries_user_date_unique unique (user_id, entry_date)
);

create index if not exists habit_entries_user_date_idx
  on public.habit_entries (user_id, entry_date desc);

create table if not exists public.user_achievements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  achievement_id text not null,
  unlocked_at timestamptz not null default now(),
  constraint user_achievements_unique unique (user_id, achievement_id)
);

-- Enable Row Level Security
alter table public.profiles enable row level security;
alter table public.habit_entries enable row level security;
alter table public.user_achievements enable row level security;

-- Profiles policies
create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- Habit entries policies
create policy "Users can view own habit entries"
  on public.habit_entries for select
  using (auth.uid() = user_id);

create policy "Users can insert own habit entries"
  on public.habit_entries for insert
  with check (auth.uid() = user_id);

create policy "Users can update own habit entries"
  on public.habit_entries for update
  using (auth.uid() = user_id);

create policy "Users can delete own habit entries"
  on public.habit_entries for delete
  using (auth.uid() = user_id);

-- User achievements policies
create policy "Users can view own achievements"
  on public.user_achievements for select
  using (auth.uid() = user_id);

create policy "Users can insert own achievements"
  on public.user_achievements for insert
  with check (auth.uid() = user_id);

-- Trigger to auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name'),
    new.raw_user_meta_data ->> 'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
