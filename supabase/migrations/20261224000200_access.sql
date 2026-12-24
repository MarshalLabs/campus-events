-- Who is who, and who may see or change what.

-- ---------- Sign-up rules ----------
create function private.setting(k text) returns text
language sql stable security definer set search_path = '' as
$$ select value from private.settings where key = k $$;

-- 'student', 'staff', or null when the address is not allowed.
create function private.email_kind(raw text) returns text
language plpgsql stable security definer set search_path = '' as $$
declare e text := lower(raw); local_part text; domain text;
begin
  if e is null or length(e) - length(replace(e, '@', '')) <> 1 then return null; end if;
  local_part := split_part(e, '@', 1);
  domain := split_part(e, '@', 2);
  if domain = private.setting('student_domain') then
    -- The student domain never counts as staff, whatever the staff list says.
    return case when local_part ~ '^[0-9]{1,20}$' then 'student' end;
  end if;
  if exists (select 1 from public.staff_allowlist where email = e) then return 'staff'; end if;
  return null;
end $$;

-- Auth hook: refuses the address before an account exists, with a clean error.
create function public.before_user_created(event jsonb) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
begin
  if private.email_kind(event->'user'->>'email') is null then
    return jsonb_build_object('error', jsonb_build_object('http_code', 403, 'message', 'email_not_allowed'));
  end if;
  return '{}'::jsonb;
end $$;

-- Second lock: holds even if the hook is switched off.
create function private.guard_auth_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    if private.email_kind(new.email) is null then
      raise exception 'email_not_allowed' using errcode = '42501';
    end if;
  elsif new.email is distinct from old.email or coalesce(new.email_change, '') <> '' then
    -- The university number comes from the email, so the email is fixed.
    raise exception 'email_change_not_allowed' using errcode = '42501';
  end if;
  -- Sign-in is by emailed code only. Without this, someone could plant a
  -- password on another student's address before that student first signs in.
  new.encrypted_password := '';
  return new;
end $$;
create trigger guard_auth_user before insert or update on auth.users
  for each row execute function private.guard_auth_user();

create function private.create_profile() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, student_number)
  values (new.id, case when private.email_kind(new.email) = 'student' then split_part(new.email, '@', 1) end);
  insert into public.notification_settings (user_id) values (new.id);
  return new;
end $$;
create trigger create_profile after insert on auth.users
  for each row execute function private.create_profile();

-- ---------- Role checks ----------
create function public.is_super_admin() returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.user_roles where user_id = auth.uid() and role = 'super_admin') $$;

create function public.is_any_admin() returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.user_roles where user_id = auth.uid()) $$;

create function public.can_manage_faculty(f uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.user_roles where user_id = auth.uid()
    and (role = 'super_admin' or (f is not null and faculty_id = f)))
$$;

-- The one check for "an admin allowed to manage this club".
create function public.can_manage_club(club_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce((select public.can_manage_faculty(c.faculty_id) from public.clubs c where c.id = can_manage_club.club_id), false)
$$;

create function public.is_club_organizer(club_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.club_members m join public.clubs c on c.id = m.club_id
    where m.club_id = is_club_organizer.club_id and m.user_id = auth.uid() and c.is_active)
$$;

create function public.can_run_club(club_id uuid) returns boolean
language sql stable security definer set search_path = '' as
$$ select public.is_club_organizer(can_run_club.club_id) or public.can_manage_club(can_run_club.club_id) $$;

create function public.can_run_event(event_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce((select public.can_run_club(e.club_id) from public.events e where e.id = can_run_event.event_id), false)
$$;

create function private.was_published(event_id uuid) returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.events e where e.id = was_published.event_id and e.published_at is not null) $$;

-- Channel membership: registered, checked in, or running the event.
create function public.is_channel_member(event_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select private.was_published(is_channel_member.event_id) and (
    exists (select 1 from public.registrations r where r.event_id = is_channel_member.event_id and r.user_id = auth.uid() and r.status = 'registered')
    or exists (select 1 from public.attendance a where a.event_id = is_channel_member.event_id and a.user_id = auth.uid())
    or public.can_run_event(is_channel_member.event_id))
$$;

create function public.can_post_in_channel(event_id uuid) returns boolean
language sql stable security definer set search_path = '' as
$$ select private.was_published(can_post_in_channel.event_id) and public.can_run_event(can_post_in_channel.event_id) $$;

create function public.can_save_absence(event_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.events e join public.registrations r on r.event_id = e.id
    where e.id = can_save_absence.event_id and e.excuses_absence and e.status in ('published','completed')
      and r.user_id = auth.uid() and r.status = 'registered')
$$;

create function public.can_edit_external(ext public.external_events) returns boolean
language sql stable security definer set search_path = '' as $$
  select public.is_super_admin()
    or (ext.suggested_by_club_id is null and ext.created_by = auth.uid() and public.is_any_admin())
    or (ext.suggested_by_club_id is not null and public.can_manage_club(ext.suggested_by_club_id))
$$;

create function private.owns_attendance(a_id uuid) returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.attendance where id = a_id and user_id = auth.uid()) $$;


-- ---------- Start closed ----------
revoke all on all tables in schema public from anon, authenticated;
do $$ declare t text; begin
  for t in select tablename from pg_tables where schemaname = 'public' loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;
alter default privileges in schema public revoke execute on functions from public, anon, authenticated;
alter default privileges revoke execute on functions from public;

-- Column grants decide which fields a person may ever write directly.
grant select on all tables in schema public to authenticated;
grant insert (name_ar, name_en), update (name_ar, name_en), delete on public.faculties to authenticated;
grant update (full_name, faculty_id, locale, interests) on public.profiles to authenticated;
grant insert (email) on public.staff_allowlist to authenticated;
grant insert (faculty_id, name_ar, name_en, description, contact, logo_url),
      update (faculty_id, name_ar, name_en, description, contact, logo_url, is_active) on public.clubs to authenticated;
grant insert (club_id, faculty_id, location_id, title_ar, title_en, description_ar, description_en, type, starts_at, ends_at,
              check_in_opens_at, check_in_closes_at, check_in_radius_m, capacity, registration_url, allows_walk_ins, cover_url),
      update (faculty_id, location_id, title_ar, title_en, description_ar, description_en, type, starts_at, ends_at,
              check_in_opens_at, check_in_closes_at, check_in_radius_m, capacity, registration_url, allows_walk_ins, cover_url)
  on public.events to authenticated;
grant insert (event_id, name, lat, lng, description), update (event_id, name, lat, lng, description), delete on public.event_booths to authenticated;
grant insert (event_id, kind, body, link_url, attachment_url, is_pinned),
      update (body, link_url, is_pinned) on public.channel_posts to authenticated;
grant insert (event_id, user_id, last_read_at, is_muted), update (event_id, user_id, last_read_at, is_muted) on public.channel_member_state to authenticated;
grant insert (attendance_id), delete on public.points_submissions to authenticated;
grant insert (title_ar, title_en, description_ar, description_en, type, field, organizer_name, starts_at, ends_at, registration_deadline,
              is_online, city, place, lat, lng, fee, eligibility, team_size, official_url, cover_url, suggested_by_club_id),
      update (title_ar, title_en, description_ar, description_en, type, field, organizer_name, starts_at, ends_at, registration_deadline,
              is_online, city, place, lat, lng, fee, eligibility, team_size, official_url, cover_url)
  on public.external_events to authenticated;
grant insert (external_event_id), delete on public.saved_external_events to authenticated;
grant insert (external_event_id, reason) on public.external_event_reports to authenticated;
grant insert (event_id, course_name, course_number, doctor_name, form_submitted_at),
      update (course_name, course_number, doctor_name, form_submitted_at), delete on public.absence_forms to authenticated;
grant update (read_at) on public.notifications to authenticated;
grant update (reminders_on, channel_messages_on) on public.notification_settings to authenticated;
grant delete on public.device_tokens to authenticated;

-- ---------- Policies ----------
create policy read on public.faculties for select to authenticated using (true);
create policy write_insert on public.faculties for insert to authenticated with check ((select public.is_super_admin()));
create policy write_update on public.faculties for update to authenticated using ((select public.is_super_admin())) with check ((select public.is_super_admin()));
create policy write_delete on public.faculties for delete to authenticated using ((select public.is_super_admin()));

create policy own on public.profiles for select to authenticated using (id = (select auth.uid()));
create policy own_update on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy super_read on public.staff_allowlist for select to authenticated using ((select public.is_super_admin()));
create policy super_add on public.staff_allowlist for insert to authenticated with check ((select public.is_super_admin()));

create policy read on public.user_roles for select to authenticated using (user_id = (select auth.uid()) or (select public.is_super_admin()));

create policy read on public.clubs for select to authenticated using (true);
create policy admin_add on public.clubs for insert to authenticated with check (public.can_manage_faculty(faculty_id));
create policy run_update on public.clubs for update to authenticated using (public.can_run_club(id)) with check (true);

create policy read on public.club_members for select to authenticated using (user_id = (select auth.uid()) or public.can_run_club(club_id));

create policy read on public.locations for select to authenticated using (true);

create policy read on public.events for select to authenticated using (published_at is not null or public.can_run_club(club_id));
create policy run_add on public.events for insert to authenticated with check (public.can_run_club(club_id) and status = 'draft');
create policy run_update on public.events for update to authenticated using (public.can_run_club(club_id)) with check (public.can_run_club(club_id));

create policy read on public.event_booths for select to authenticated using (private.was_published(event_id) or public.can_run_event(event_id));
create policy run_add on public.event_booths for insert to authenticated with check (public.can_run_event(event_id));
create policy run_update on public.event_booths for update to authenticated using (public.can_run_event(event_id)) with check (public.can_run_event(event_id));
create policy run_delete on public.event_booths for delete to authenticated using (public.can_run_event(event_id));

create policy read on public.registrations for select to authenticated using (user_id = (select auth.uid()) or public.can_run_event(event_id));

create policy read on public.channel_posts for select to authenticated using (deleted_at is null and public.is_channel_member(event_id));
create policy post on public.channel_posts for insert to authenticated with check (public.can_post_in_channel(event_id) and author_id = (select auth.uid()));
create policy edit on public.channel_posts for update to authenticated using (public.can_post_in_channel(event_id)) with check (public.can_post_in_channel(event_id));

create policy own on public.channel_member_state for select to authenticated using (user_id = (select auth.uid()));
create policy own_add on public.channel_member_state for insert to authenticated with check (user_id = (select auth.uid()) and public.is_channel_member(event_id));
create policy own_update on public.channel_member_state for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()) and public.is_channel_member(event_id));

create policy read on public.attendance for select to authenticated using (user_id = (select auth.uid()) or public.can_run_event(event_id));

-- Points are private to the student; only admins of that club can review them.
create policy read on public.points_ledger for select to authenticated using (user_id = (select auth.uid())
  or exists (select 1 from public.attendance a join public.events e on e.id = a.event_id where a.id = attendance_id and public.can_manage_club(e.club_id)));

create policy own on public.points_submissions for select to authenticated using (user_id = (select auth.uid()));
create policy own_add on public.points_submissions for insert to authenticated
  with check (user_id = (select auth.uid()) and method = 'paper' and status = 'submitted' and private.owns_attendance(attendance_id));
create policy own_undo on public.points_submissions for delete to authenticated using (user_id = (select auth.uid()) and method = 'paper');

create policy read on public.external_events for select to authenticated using (
  status = 'published' or public.can_edit_external(external_events)
  or (suggested_by_club_id is not null and public.is_club_organizer(suggested_by_club_id)));
create policy add on public.external_events for insert to authenticated with check (
  (suggested_by_club_id is null and public.is_any_admin()) or (suggested_by_club_id is not null and public.can_run_club(suggested_by_club_id)));
create policy edit on public.external_events for update to authenticated using (public.can_edit_external(external_events)
  -- A club may fix its own suggestion until it is approved.
  or (status in ('pending','rejected') and suggested_by_club_id is not null and public.is_club_organizer(suggested_by_club_id))) with check (true);

create policy own on public.saved_external_events for select to authenticated using (user_id = (select auth.uid()));
create policy own_add on public.saved_external_events for insert to authenticated with check (user_id = (select auth.uid())
  and exists (select 1 from public.external_events x where x.id = external_event_id and x.status = 'published'));
create policy own_delete on public.saved_external_events for delete to authenticated using (user_id = (select auth.uid()));

create policy read on public.external_event_reports for select to authenticated using (user_id = (select auth.uid())
  or exists (select 1 from public.external_events x where x.id = external_event_id and public.can_edit_external(x)));
create policy own_add on public.external_event_reports for insert to authenticated with check (user_id = (select auth.uid())
  and exists (select 1 from public.external_events x where x.id = external_event_id and x.status = 'published'));

create policy own on public.absence_forms for select to authenticated using (user_id = (select auth.uid()));
create policy own_add on public.absence_forms for insert to authenticated with check (user_id = (select auth.uid()) and public.can_save_absence(event_id));
create policy own_update on public.absence_forms for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()) and public.can_save_absence(event_id));
create policy own_delete on public.absence_forms for delete to authenticated using (user_id = (select auth.uid()));

create policy own on public.notifications for select to authenticated using (user_id = (select auth.uid()));
create policy own_read on public.notifications for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own on public.notification_settings for select to authenticated using (user_id = (select auth.uid()));
create policy own_update on public.notification_settings for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own on public.device_tokens for select to authenticated using (user_id = (select auth.uid()));
create policy own_delete on public.device_tokens for delete to authenticated using (user_id = (select auth.uid()));

create policy super_read on public.audit_log for select to authenticated using ((select public.is_super_admin()));

-- ---------- Files ----------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('public-media', 'public-media', true, 5242880, array['image/png','image/jpeg','image/webp']),
  ('channel-files', 'channel-files', false, 10485760, array['image/png','image/jpeg','image/webp','application/pdf']);

create function private.folder_uuid(path text) returns uuid
language plpgsql immutable set search_path = '' as $$
begin return split_part(path, '/', 1)::uuid; exception when others then return null; end $$;

-- public-media: <club id>/file. channel-files: <event id>/file.
create policy club_media_add on storage.objects for insert to authenticated with check (bucket_id = 'public-media' and public.can_run_club(private.folder_uuid(name)));
create policy club_media_delete on storage.objects for delete to authenticated using (bucket_id = 'public-media' and public.can_run_club(private.folder_uuid(name)));
create policy club_media_read on storage.objects for select to authenticated using (bucket_id = 'public-media');
create policy channel_file_read on storage.objects for select to authenticated using (bucket_id = 'channel-files' and public.is_channel_member(private.folder_uuid(name)));
create policy channel_file_add on storage.objects for insert to authenticated with check (bucket_id = 'channel-files' and public.can_post_in_channel(private.folder_uuid(name)));
create policy channel_file_delete on storage.objects for delete to authenticated using (bucket_id = 'channel-files' and public.can_post_in_channel(private.folder_uuid(name)));
