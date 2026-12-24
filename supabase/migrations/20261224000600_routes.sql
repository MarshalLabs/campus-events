-- The way to a place, one instruction per row, for "Directions" and "Step by step".
-- Rows with is_step_free = true are a separate route without stairs.
create table public.route_steps (
  id uuid primary key default gen_random_uuid(),
  location_id uuid not null references public.locations(id) on delete cascade,
  start_point text not null check (start_point in ('gate', 'faculty', 'parking')),
  is_step_free boolean not null default false,
  position int not null check (position > 0),
  title_ar text not null check (length(trim(title_ar)) > 0),
  title_en text not null check (length(trim(title_en)) > 0),
  text_ar text not null default '',
  text_en text not null default '',
  -- What the person sees when they did the step right.
  landmark_ar text,
  landmark_en text,
  photo_url text check (photo_url ~ '^https?://[^\s]+$'),
  -- The drawing to show until there is a photo.
  picture text not null default 'path' check (picture in ('gate', 'path', 'building', 'stairs', 'door')),
  minutes int check (minutes between 0 and 60),
  -- Set to true only after someone walked it on campus.
  is_verified boolean not null default false,
  unique (location_id, start_point, is_step_free, position)
);
alter table public.route_steps enable row level security;
revoke all on public.route_steps from anon, authenticated;
grant select, insert, update, delete on public.route_steps to authenticated;
create policy read on public.route_steps for select to authenticated using (true);
create policy write_insert on public.route_steps for insert to authenticated with check ((select public.is_super_admin()));
create policy write_update on public.route_steps for update to authenticated using ((select public.is_super_admin())) with check ((select public.is_super_admin()));
create policy write_delete on public.route_steps for delete to authenticated using ((select public.is_super_admin()));
