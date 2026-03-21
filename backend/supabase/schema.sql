create table users (
  id uuid primary key,
  display_name text not null,
  locale text default 'en',
  tz text not null,
  method text default 'umm_al_qura',
  madhhab text default 'shafi',
  high_lat_rule text,
  avatar_seed int,
  max_groups int default 5 check (max_groups <= 5),
  created_at timestamptz default now()
);

create table groups (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_by uuid references users(id) on delete cascade,
  created_at timestamptz default now()
);

create table group_members (
  group_id uuid references groups(id) on delete cascade,
  user_id uuid references users(id) on delete cascade,
  role text default 'member',
  joined_at timestamptz default now(),
  primary key (group_id, user_id)
);

create table day_statuses (
  user_id uuid references users(id) on delete cascade,
  date date not null,
  fajr_status text default 'unmarked',
  fajr_marked_at timestamptz,
  dhuhr_status text default 'unmarked',
  dhuhr_marked_at timestamptz,
  asr_status text default 'unmarked',
  asr_marked_at timestamptz,
  maghrib_status text default 'unmarked',
  maghrib_marked_at timestamptz,
  isha_status text default 'unmarked',
  isha_marked_at timestamptz,
  primary key (user_id, date)
);

create table device_tokens (
  user_id uuid references users(id) on delete cascade,
  token text not null,
  platform text check (platform in ('ios')),
  updated_at timestamptz default now(),
  primary key (user_id, token)
);

create table support_alert_jobs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references users(id) on delete cascade,
  date date not null,
  prayer text check (prayer in ('fajr', 'dhuhr', 'asr', 'maghrib', 'isha')),
  run_at timestamptz not null,
  fired boolean default false,
  fired_at timestamptz
);

create index support_alert_jobs_run_at_idx on support_alert_jobs (run_at);
create index group_members_user_id_idx on group_members (user_id);
