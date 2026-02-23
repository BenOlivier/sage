-- Sage: profiles and usage tables
-- Run via Supabase dashboard SQL editor or `supabase db push`

-- =============================================================================
-- PROFILES
-- =============================================================================

create table public.profiles (
  id         uuid references auth.users on delete cascade primary key,
  created_at timestamptz default now() not null,
  tier       text default 'free' not null check (tier in ('free', 'pro'))
);

alter table public.profiles enable row level security;

-- Users can read their own profile
create policy "Users can read own profile"
  on public.profiles for select
  using (auth.uid() = id);

-- Users can update their own profile
create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- Auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id)
  values (new.id);
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- =============================================================================
-- USAGE (rate limiting)
-- =============================================================================

create table public.usage (
  id            bigint generated always as identity primary key,
  user_id       uuid references public.profiles(id) on delete cascade not null,
  date          date default current_date not null,
  message_count int default 0 not null,

  unique (user_id, date)
);

alter table public.usage enable row level security;

-- Users can read their own usage
create policy "Users can read own usage"
  on public.usage for select
  using (auth.uid() = user_id);

-- Only service_role (Edge Functions) can insert/update usage
-- No insert/update policies for anon or authenticated —
-- the Edge Function uses the service_role key to manage usage rows.
