-- Tables, constraints and indexes. Access rules are in later files.
create extension if not exists pgcrypto with schema extensions;

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

-- Server settings. Not reachable through the API.
create table private.settings (key text primary key, value text not null);
insert into private.settings values
  ('student_domain', 'students.asu.edu.jo'),
  ('qr_secret', encode(extensions.gen_random_bytes(32), 'hex')),
  ('qr_ttl_seconds', '45');

create table public.faculties (
  id uuid primary key default gen_random_uuid(),
  name_ar text not null unique check (length(trim(name_ar)) > 0),
  name_en text not null unique check (length(trim(name_en)) > 0),
  created_at timestamptz not null default now()
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  student_number text unique,
  full_name text check (full_name is null or length(trim(full_name)) between 2 and 120),
  faculty_id uuid references public.faculties(id) on delete set null,
  locale text not null default 'ar' check (locale in ('ar', 'en')),
  interests text[] not null default '{}',
  created_at timestamptz not null default now()
);

create table public.staff_allowlist (
  id uuid primary key default gen_random_uuid(),
  email text not null unique check (email = lower(trim(email)) and email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  added_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null check (role in ('faculty_admin', 'super_admin')),
  faculty_id uuid references public.faculties(id) on delete cascade,
  created_at timestamptz not null default now(),
  check ((role = 'faculty_admin') = (faculty_id is not null)),
  unique nulls not distinct (user_id, role, faculty_id)
);

create table public.clubs (
  id uuid primary key default gen_random_uuid(),
  faculty_id uuid references public.faculties(id) on delete set null,
  name_ar text not null check (length(trim(name_ar)) > 0),
  name_en text not null check (length(trim(name_en)) > 0),
  description text,
  logo_url text,
  contact text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.club_members (
  id uuid primary key default gen_random_uuid(),
  club_id uuid not null references public.clubs(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null check (role in ('president', 'deputy')),
  created_at timestamptz not null default now(),
  unique (club_id, user_id),
  unique (club_id, role)
);
create index on public.club_members (user_id);

create table public.locations (
  id uuid primary key default gen_random_uuid(),
  name_ar text not null,
  name_en text not null,
  type text not null check (type in ('building', 'hall', 'outdoor')),
  parent_id uuid references public.locations(id) on delete cascade,
  floor text,
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  directions_ar text,
  directions_en text,
  photo_url text,
  is_verified boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.events (
  id uuid primary key default gen_random_uuid(),
  club_id uuid not null references public.clubs(id) on delete restrict,
  faculty_id uuid references public.faculties(id) on delete restrict,
  location_id uuid references public.locations(id) on delete restrict,
  title_ar text not null check (length(trim(title_ar)) between 2 and 140),
  title_en text not null check (length(trim(title_en)) between 2 and 140),
  description_ar text not null default '',
  description_en text not null default '',
  type text not null check (type in ('workshop','lecture','competition','volunteering','exhibition','sports','cultural','other')),
  status text not null default 'draft' check (status in ('draft','pending','published','completed','rejected','cancelled')),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  check_in_opens_at timestamptz not null,
  check_in_closes_at timestamptz not null,
  check_in_radius_m int check (check_in_radius_m between 30 and 2000),
  capacity int check (capacity > 0),
  points int check (points >= 0),
  registration_url text check (registration_url ~ '^https://[^\s]+$'),
  allows_walk_ins boolean not null default false,
  excuses_absence boolean not null default false,
  cover_url text,
  rejection_reason text,
  published_at timestamptz,
  created_by uuid default auth.uid() references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  check (ends_at > starts_at),
  check (check_in_closes_at > check_in_opens_at),
  check (status not in ('published','completed') or (faculty_id is not null and points is not null))
);
create index on public.events (status, starts_at);
create index on public.events (club_id);
create index on public.events (faculty_id);
create index on public.events (location_id);

-- One pin per event in the MVP.
create table public.event_booths (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null unique references public.events(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  description text,
  created_at timestamptz not null default now()
);

create table public.registrations (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  source text not null check (source in ('app', 'external')),
  status text not null check (status in ('registered', 'waitlisted', 'cancelled')),
  status_changed_at timestamptz not null default clock_timestamp(),
  created_at timestamptz not null default now(),
  unique (event_id, user_id)
);
create index on public.registrations (user_id, status);
create index on public.registrations (event_id, status, status_changed_at);

create table public.channel_posts (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  author_id uuid default auth.uid() references public.profiles(id) on delete set null,
  kind text not null check (kind in ('message', 'alert')),
  body text not null check (length(trim(body)) between 1 and 2000),
  link_url text check (link_url ~ '^https://[^\s]+$'),
  attachment_url text,
  is_pinned boolean not null default false,
  -- Set on automatic posts so the app can show them in the reader's language.
  system_kind text check (system_kind in ('time_changed','place_changed','time_place_changed','cancelled')),
  edited_at timestamptz,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  -- An attachment must live in this event's own folder.
  check (attachment_url is null or attachment_url like event_id::text || '/%')
);
create index on public.channel_posts (event_id, created_at desc);

create table public.channel_member_state (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  last_read_at timestamptz,
  is_muted boolean not null default false,
  created_at timestamptz not null default now(),
  unique (event_id, user_id)
);

create table public.attendance (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete restrict,
  user_id uuid not null references public.profiles(id) on delete cascade,
  method text not null check (method in ('qr', 'manual')),
  checked_in_at timestamptz not null default now(),
  recorded_by uuid references public.profiles(id) on delete set null,
  reason text,
  created_at timestamptz not null default now(),
  check (method = 'qr' or length(trim(reason)) > 0),
  unique (event_id, user_id)
);
create index on public.attendance (user_id);

create table public.points_ledger (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  attendance_id uuid not null references public.attendance(id) on delete cascade,
  kind text not null check (kind in ('award', 'reversal')),
  amount int not null,
  reason text,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  check ((kind = 'award' and amount >= 0) or (kind = 'reversal' and amount <= 0 and length(trim(reason)) > 0)),
  unique (attendance_id, kind)
);
create index on public.points_ledger (user_id);

create table public.points_submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  attendance_id uuid not null unique references public.attendance(id) on delete cascade,
  method text not null default 'paper' check (method in ('paper', 'api')),
  status text not null default 'submitted' check (status in ('submitted', 'sent', 'confirmed')),
  submitted_at timestamptz not null default now(),
  external_ref text,
  created_at timestamptz not null default now()
);

create table public.external_events (
  id uuid primary key default gen_random_uuid(),
  title_ar text not null check (length(trim(title_ar)) between 2 and 140),
  title_en text not null check (length(trim(title_en)) between 2 and 140),
  description_ar text not null default '',
  description_en text not null default '',
  type text not null check (type in ('competition','hackathon','workshop','conference')),
  field text not null default 'other' check (field in ('technology','engineering','business','design','science','health','humanities','law','other')),
  organizer_name text not null check (length(trim(organizer_name)) > 0),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  registration_deadline timestamptz not null,
  is_online boolean not null default false,
  city text,
  place text,
  lat double precision check (lat between -90 and 90),
  lng double precision check (lng between -180 and 180),
  fee numeric(8,2) not null default 0 check (fee >= 0),
  eligibility text,
  team_size text,
  official_url text not null unique check (official_url ~ '^https://[^\s/]+\.[^\s]+$'),
  cover_url text,
  status text not null default 'pending' check (status in ('pending','published','rejected','removed')),
  rejection_reason text,
  suggested_by_club_id uuid references public.clubs(id) on delete set null,
  created_by uuid default auth.uid() references public.profiles(id) on delete set null,
  approved_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  check (ends_at > starts_at),
  check (registration_deadline <= ends_at),
  check (is_online or city is not null),
  check ((lat is null) = (lng is null))
);
create index on public.external_events (status, registration_deadline);
create index on public.external_events (suggested_by_club_id);

create table public.saved_external_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  external_event_id uuid not null references public.external_events(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, external_event_id)
);
create index on public.saved_external_events (external_event_id);

create table public.external_event_reports (
  id uuid primary key default gen_random_uuid(),
  external_event_id uuid not null references public.external_events(id) on delete cascade,
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  reason text not null check (length(trim(reason)) between 3 and 500),
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  unique (external_event_id, user_id)
);

create table public.absence_forms (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  event_id uuid not null references public.events(id) on delete cascade,
  course_name text not null check (length(trim(course_name)) between 1 and 120),
  course_number text not null check (length(trim(course_number)) between 1 and 30),
  doctor_name text not null check (length(trim(doctor_name)) between 1 and 120),
  form_submitted_at timestamptz,
  created_at timestamptz not null default now(),
  unique (user_id, event_id, course_number)
);
create index on public.absence_forms (event_id);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null,
  title text not null,
  body text not null,
  target_type text not null check (target_type in ('event','channel','external_event','review_event','review_external','absence','organizer_event')),
  target_id uuid not null,
  read_at timestamptz,
  -- Same key for the same person is sent once. Used for reminders.
  dedupe_key text,
  push_sent_at timestamptz,
  created_at timestamptz not null default now(),
  unique (user_id, dedupe_key)
);
create index on public.notifications (user_id, created_at desc);
create index on public.notifications (created_at) where push_sent_at is null;

create table public.notification_settings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique default auth.uid() references public.profiles(id) on delete cascade,
  reminders_on boolean not null default true,
  channel_messages_on boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  token text not null unique,
  platform text not null check (platform in ('android', 'ios')),
  created_at timestamptz not null default now()
);
create index on public.device_tokens (user_id);

create table public.audit_log (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb not null default '{}',
  created_at timestamptz not null default now()
);
create index on public.audit_log (created_at desc);
