-- Check-in, points, outside events, people, account deletion, scheduled jobs.

create function private.sign(payload text) returns text
language sql stable security definer set search_path = '' as
$$ select encode(extensions.hmac(payload, private.setting('qr_secret'), 'sha256'), 'hex') $$;

-- Token: <event id>.<expiry, unix seconds>.<signature>
create function private.make_token(p_event uuid, p_expires timestamptz) returns text
language sql stable security definer set search_path = '' as $$
  select p || '.' || private.sign(p) from (select p_event::text || '.' || floor(extract(epoch from p_expires))::bigint::text as p) x
$$;

create function public.issue_check_in_token(p_event uuid) returns table (token text, expires_at timestamptz)
language plpgsql security definer set search_path = '' as $$
declare e public.events; x timestamptz := now() + make_interval(secs => private.setting('qr_ttl_seconds')::int);
begin
  select * into e from public.events where id = p_event;
  if e.id is null or not public.can_run_club(e.club_id) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if e.status <> 'published' then raise exception 'event_not_open'; end if;
  if now() < e.check_in_opens_at then raise exception 'check_in_not_open'; end if;
  if now() > e.check_in_closes_at then raise exception 'check_in_closed'; end if;
  return query select private.make_token(e.id, x), x;
end $$;

create function private.record_attendance(e public.events, p_user uuid, p_method text, p_by uuid, p_reason text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare a uuid;
begin
  insert into public.attendance (event_id, user_id, method, recorded_by, reason) values (e.id, p_user, p_method, p_by, p_reason)
    on conflict (event_id, user_id) do nothing returning id into a;
  if a is null then raise exception 'already_checked_in'; end if;
  insert into public.points_ledger (user_id, attendance_id, kind, amount, created_by) values (p_user, a, 'award', e.points, p_by);
  return a;
end $$;

create function private.may_attend(e public.events, p_user uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select e.allows_walk_ins or exists (select 1 from public.registrations where event_id = e.id and user_id = p_user and status = 'registered')
$$;

-- Where the event is, for the optional distance check.
create function private.event_point(p_event uuid, out lat double precision, out lng double precision)
language sql stable security definer set search_path = '' as $$
  select coalesce(b.lat, l.lat), coalesce(b.lng, l.lng) from public.events e
  left join public.event_booths b on b.event_id = e.id left join public.locations l on l.id = e.location_id where e.id = p_event
$$;

create function public.check_in(p_token text, p_lat double precision default null, p_lng double precision default null) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare parts text[] := string_to_array(p_token, '.'); e public.events; a uuid; pt record; dist double precision;
begin
  if (select student_number from public.profiles where id = auth.uid()) is null then raise exception 'students_only' using errcode = '42501'; end if;
  if p_token is null or array_length(parts, 1) <> 3 or parts[2] !~ '^[0-9]{1,12}$' or private.sign(parts[1] || '.' || parts[2]) <> parts[3] then
    raise exception 'token_invalid';
  end if;
  if to_timestamp(parts[2]::bigint) < now() then raise exception 'token_expired'; end if;
  select * into e from public.events where id = parts[1]::uuid for share;
  if e.id is null or e.status <> 'published' then raise exception 'event_not_open'; end if;
  if now() < e.check_in_opens_at then raise exception 'check_in_not_open'; end if;
  if now() > e.check_in_closes_at then raise exception 'check_in_closed'; end if;
  if exists (select 1 from public.attendance where event_id = e.id and user_id = auth.uid()) then raise exception 'already_checked_in'; end if;
  if not private.may_attend(e, auth.uid()) then raise exception 'not_registered'; end if;
  if e.check_in_radius_m is not null then
    if p_lat is null or p_lng is null then raise exception 'location_required'; end if;
    select * into pt from private.event_point(e.id);
    dist := 2 * 6371000 * asin(sqrt(power(sin(radians(p_lat - pt.lat) / 2), 2) + cos(radians(pt.lat)) * cos(radians(p_lat)) * power(sin(radians(p_lng - pt.lng) / 2), 2)));
    if dist > e.check_in_radius_m then raise exception 'too_far'; end if;
  end if;
  a := private.record_attendance(e, auth.uid(), 'qr', null, null);
  return jsonb_build_object('attendance_id', a, 'event_id', e.id, 'title_ar', e.title_ar, 'title_en', e.title_en, 'points', e.points);
end $$;

create function public.manual_check_in(p_event uuid, p_student_number text, p_reason text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare e public.events; u uuid; a uuid;
begin
  select * into e from public.events where id = p_event for share;
  if e.id is null or not public.can_run_club(e.club_id) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if coalesce(trim(p_reason), '') = '' then raise exception 'reason_required'; end if;
  -- The event may already be marked completed; late fixes are allowed for a day.
  if e.status not in ('published', 'completed') then raise exception 'event_not_open'; end if;
  if now() < e.check_in_opens_at then raise exception 'check_in_not_open'; end if;
  if now() > greatest(e.ends_at, e.check_in_closes_at) + interval '1 day' then raise exception 'check_in_closed'; end if;
  select id into u from public.profiles where student_number = trim(p_student_number);
  if u is null then raise exception 'student_not_found'; end if;
  if u = auth.uid() then raise exception 'cannot_check_in_self' using errcode = '42501'; end if;
  if not private.may_attend(e, u) then raise exception 'not_registered'; end if;
  a := private.record_attendance(e, u, 'manual', auth.uid(), trim(p_reason));
  perform private.audit('manual_check_in', 'attendance', a, jsonb_build_object('event_id', e.id, 'reason', trim(p_reason)));
  return a;
end $$;

create function public.reverse_points(p_attendance uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
declare l public.points_ledger; c uuid;
begin
  select e.club_id into c from public.attendance a join public.events e on e.id = a.event_id where a.id = p_attendance;
  if c is null or not public.can_manage_club(c) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if coalesce(trim(p_reason), '') = '' then raise exception 'reason_required'; end if;
  select * into l from public.points_ledger where attendance_id = p_attendance and kind = 'award';
  insert into public.points_ledger (user_id, attendance_id, kind, amount, reason, created_by)
    values (l.user_id, p_attendance, 'reversal', -l.amount, trim(p_reason), auth.uid())
    on conflict (attendance_id, kind) do nothing;
  if not found then raise exception 'already_reversed'; end if;
  perform private.audit('reverse_points', 'attendance', p_attendance, jsonb_build_object('amount', -l.amount, 'reason', trim(p_reason)));
end $$;

-- Append-only, for everyone including the owner role. Rows go only with the deleted account.
create function private.guard_ledger() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'DELETE' and not exists (select 1 from public.profiles where id = old.user_id) then return old; end if;
  -- Deleting an admin's account clears created_by and nothing else.
  if tg_op = 'UPDATE' and new.created_by is null and (new.id, new.user_id, new.attendance_id, new.kind, new.amount, new.reason, new.created_at)
     is not distinct from (old.id, old.user_id, old.attendance_id, old.kind, old.amount, old.reason, old.created_at) then return new; end if;
  raise exception 'ledger_is_append_only' using errcode = '42501';
end $$;
create trigger guard_ledger before update or delete on public.points_ledger for each row execute function private.guard_ledger();

-- ---------- Outside ASU ----------
create function private.prepare_external() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    if auth.uid() is null then return new; end if; -- seed data
    if new.suggested_by_club_id is null then new.status := 'published'; new.approved_by := auth.uid();
    else new.status := 'pending'; new.approved_by := null; end if;
  elsif old.status = 'rejected' and new.status = 'rejected' and public.is_club_organizer(new.suggested_by_club_id) then
    new.status := 'pending'; new.rejection_reason := null;
  end if;
  return new;
end $$;
create trigger prepare_external before insert or update on public.external_events for each row execute function private.prepare_external();

create function private.after_external() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.status = 'pending' and (tg_op = 'INSERT' or old.status <> 'pending') then
    perform private.notify(a, 'review_external', 'اقتراح فعالية خارج الجامعة', 'An outside event is waiting for approval',
      '«' || new.title_ar || '»', '"' || new.title_en || '"', 'review_external', new.id) from private.external_admins(new) a;
  end if;
  if tg_op = 'UPDATE' and old.status = 'published' and (new.status <> 'published'
     or (new.starts_at, new.ends_at, new.registration_deadline, new.is_online, new.city, new.place, new.official_url, new.fee) is distinct from
        (old.starts_at, old.ends_at, old.registration_deadline, old.is_online, old.city, old.place, old.official_url, old.fee)) then
    perform private.notify(s.user_id, 'external_changed',
      case when new.status = 'published' then 'تغيّرت تفاصيل فعالية محفوظة' else 'أُزيلت فعالية محفوظة' end,
      case when new.status = 'published' then 'A saved event changed' else 'A saved event was removed' end,
      '«' || new.title_ar || '»', '"' || new.title_en || '"', 'external_event', new.id)
    from public.saved_external_events s where s.external_event_id = new.id;
  end if;
  return new;
end $$;
create trigger after_external after insert or update on public.external_events for each row execute function private.after_external();

-- A saved listing stays readable to those who saved it, even after removal.
create function private.saved_by_me(x uuid) returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.saved_external_events where external_event_id = x and user_id = auth.uid()) $$;
create policy read_saved on public.external_events for select to authenticated using (status = 'removed' and private.saved_by_me(id));

create function public.review_external(p_id uuid, p_approve boolean, p_reason text default null) returns void
language plpgsql security definer set search_path = '' as $$
declare x public.external_events;
begin
  select * into x from public.external_events where id = p_id for update;
  if x.id is null or not public.can_edit_external(x)
     or exists (select 1 from public.club_members where club_id = x.suggested_by_club_id and user_id = auth.uid()) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if x.status <> 'pending' then raise exception 'wrong_status'; end if;
  if not p_approve and coalesce(trim(p_reason), '') = '' then raise exception 'reason_required'; end if;
  update public.external_events set status = case when p_approve then 'published' else 'rejected' end,
    approved_by = case when p_approve then auth.uid() end, rejection_reason = case when not p_approve then trim(p_reason) end where id = p_id;
  perform private.notify(l, case when p_approve then 'suggestion_approved' else 'suggestion_rejected' end,
    case when p_approve then 'تمت الموافقة على الاقتراح' else 'لم تتم الموافقة على الاقتراح' end,
    case when p_approve then 'Suggestion approved' else 'Suggestion not approved' end,
    '«' || x.title_ar || '»' || coalesce(': ' || trim(p_reason), ''), '"' || x.title_en || '"' || coalesce(': ' || trim(p_reason), ''),
    'external_event', x.id) from private.club_leaders(x.suggested_by_club_id) l;
  perform private.audit(case when p_approve then 'approve_external' else 'reject_external' end, 'external_event', p_id, jsonb_build_object('reason', p_reason));
end $$;

create function public.remove_external(p_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare x public.external_events;
begin
  select * into x from public.external_events where id = p_id for update;
  if x.id is null or not public.can_edit_external(x) then raise exception 'not_allowed' using errcode = '42501'; end if;
  update public.external_events set status = 'removed' where id = p_id;
  update public.external_event_reports set resolved_at = now() where external_event_id = p_id and resolved_at is null;
  perform private.audit('remove_external', 'external_event', p_id);
end $$;

create function public.resolve_reports(p_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare x public.external_events;
begin
  select * into x from public.external_events where id = p_id;
  if x.id is null or not public.can_edit_external(x) then raise exception 'not_allowed' using errcode = '42501'; end if;
  update public.external_event_reports set resolved_at = now() where external_event_id = p_id and resolved_at is null;
  perform private.audit('resolve_reports', 'external_event', p_id);
end $$;

create function private.after_report() returns trigger
language plpgsql security definer set search_path = '' as $$
declare x public.external_events;
begin
  select * into x from public.external_events where id = new.external_event_id;
  perform private.notify(a, 'external_reported', 'بلاغ عن فعالية خارج الجامعة', 'An outside event was reported',
    '«' || x.title_ar || '»: ' || new.reason, '"' || x.title_en || '": ' || new.reason, 'review_external', x.id) from private.external_admins(x) a;
  return new;
end $$;
create trigger after_report after insert on public.external_event_reports for each row execute function private.after_report();

-- ---------- People ----------
create function private.user_by_login(p_login text) returns uuid
language sql stable security definer set search_path = '' as $$
  select id from auth.users where email = case when trim(p_login) ~ '^[0-9]+$' then trim(p_login) || '@' || private.setting('student_domain') else lower(trim(p_login)) end
$$;

create function public.set_club_leader(p_club uuid, p_role text, p_student_number text) returns void
language plpgsql security definer set search_path = '' as $$
declare u uuid;
begin
  if not public.can_manage_club(p_club) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if p_role not in ('president', 'deputy') then raise exception 'wrong_role'; end if;
  select id into u from public.profiles where student_number = trim(p_student_number);
  if u is null then raise exception 'student_not_found'; end if;
  delete from public.club_members where club_id = p_club and (role = p_role or user_id = u);
  insert into public.club_members (club_id, user_id, role) values (p_club, u, p_role);
  perform private.audit('set_leader', 'club', p_club, jsonb_build_object('role', p_role, 'user_id', u));
end $$;

create function public.remove_club_leader(p_club uuid, p_role text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public.can_manage_club(p_club) then raise exception 'not_allowed' using errcode = '42501'; end if;
  delete from public.club_members where club_id = p_club and role = p_role;
  perform private.audit('remove_leader', 'club', p_club, jsonb_build_object('role', p_role));
end $$;

create function public.club_leaders(p_club uuid) returns table (role text, full_name text, student_number text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.can_run_club(p_club) then raise exception 'not_allowed' using errcode = '42501'; end if;
  return query select m.role, p.full_name, p.student_number from public.club_members m join public.profiles p on p.id = m.user_id where m.club_id = p_club order by m.role desc;
end $$;

create function public.grant_faculty_admin(p_login text, p_faculty uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare u uuid := private.user_by_login(p_login);
begin
  if not public.is_super_admin() then raise exception 'not_allowed' using errcode = '42501'; end if;
  if u is null then raise exception 'user_not_found'; end if;
  insert into public.user_roles (user_id, role, faculty_id) values (u, 'faculty_admin', p_faculty) on conflict do nothing;
  perform private.audit('grant_admin', 'profile', u, jsonb_build_object('faculty_id', p_faculty));
end $$;

create function public.revoke_faculty_admin(p_role_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare u uuid;
begin
  if not public.is_super_admin() then raise exception 'not_allowed' using errcode = '42501'; end if;
  delete from public.user_roles where id = p_role_id and role = 'faculty_admin' returning user_id into u;
  if u is null then raise exception 'user_not_found'; end if;
  perform private.audit('revoke_admin', 'profile', u);
end $$;

create function public.list_faculty_admins() returns table (role_id uuid, faculty_id uuid, full_name text, email text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_super_admin() then raise exception 'not_allowed' using errcode = '42501'; end if;
  return query select r.id, r.faculty_id, p.full_name, u.email::text from public.user_roles r
    join public.profiles p on p.id = r.user_id join auth.users u on u.id = r.user_id where r.role = 'faculty_admin' order by u.email;
end $$;

-- Takes the address off the list, ends the person's sessions and removes their roles.
create function public.remove_staff(p_email text) returns void
language plpgsql security definer set search_path = '' as $$
declare u uuid;
begin
  if not public.is_super_admin() then raise exception 'not_allowed' using errcode = '42501'; end if;
  select id into u from auth.users where email = lower(trim(p_email));
  if u = auth.uid() then raise exception 'cannot_remove_self'; end if;
  delete from public.staff_allowlist where email = lower(trim(p_email));
  if u is not null then
    delete from public.user_roles where user_id = u;
    update auth.users set banned_until = 'infinity' where id = u;
    delete from auth.sessions where user_id = u;
  end if;
  perform private.audit('remove_staff', 'staff', u, '{}');
end $$;

-- Adding the address again restores sign-in.
create function private.after_staff_added() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is not null then new.added_by := auth.uid(); end if;
  update auth.users set banned_until = null where email = new.email and banned_until is not null;
  return new;
end $$;
create trigger after_staff_added before insert on public.staff_allowlist for each row execute function private.after_staff_added();

create function public.delete_account() returns void
language plpgsql security definer set search_path = '' as $$
declare ev uuid; me uuid := auth.uid();
begin
  if me is null then raise exception 'not_allowed' using errcode = '42501'; end if;
  -- Give the seats back first, so the waitlist moves.
  for ev in select r.event_id from public.registrations r join public.events e on e.id = r.event_id
            where r.user_id = me and r.status = 'registered' and e.status = 'published' and e.starts_at > now()
              and not exists (select 1 from public.attendance a where a.event_id = e.id and a.user_id = me) loop
    perform public.cancel_registration(ev);
  end loop;
  delete from auth.users where id = me;
  insert into public.audit_log (action, entity_type) values ('delete_account', 'profile');
end $$;

-- ---------- Scheduled jobs ----------
create function private.run_jobs() returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.events set status = 'completed' where status = 'published' and greatest(ends_at, check_in_closes_at) <= now();

  -- One day before. Skipped for people who registered less than a day ahead: they just got a confirmation.
  perform private.notify(r.user_id, 'reminder_day', 'تذكير: غدًا', 'Reminder: tomorrow',
    '«' || e.title_ar || '»، ' || private.when_ar(e.starts_at), '"' || e.title_en || '", ' || private.when_ar(e.starts_at), 'event', e.id, 'day:' || e.id || ':' || e.starts_at)
  from public.registrations r join public.events e on e.id = r.event_id join public.notification_settings s on s.user_id = r.user_id
  where r.status = 'registered' and e.status = 'published' and s.reminders_on
    and e.starts_at > now() + interval '2 hours' and e.starts_at <= now() + interval '24 hours' and r.status_changed_at < e.starts_at - interval '24 hours';

  perform private.notify(r.user_id, 'reminder_hour', 'تبدأ بعد ساعة أو أقل', 'Starts within an hour',
    '«' || e.title_ar || '»، ' || private.when_ar(e.starts_at), '"' || e.title_en || '", ' || private.when_ar(e.starts_at), 'event', e.id, 'hour:' || e.id || ':' || e.starts_at)
  from public.registrations r join public.events e on e.id = r.event_id join public.notification_settings s on s.user_id = r.user_id
  where r.status = 'registered' and e.status = 'published' and s.reminders_on
    and e.starts_at > now() and e.starts_at <= now() + interval '1 hour' and r.status_changed_at < e.starts_at - interval '1 hour';

  -- Saved outside events: 3 days and 1 day before the deadline, 1 day before the event.
  perform private.notify(s.user_id, 'external_' || k.kind, k.t_ar, k.t_en, '«' || x.title_ar || '»، ' || private.when_ar(k.at), '"' || x.title_en || '", ' || private.when_ar(k.at),
    'external_event', x.id, k.kind || ':' || x.id || ':' || k.at)
  from public.saved_external_events s join public.external_events x on x.id = s.external_event_id
  join public.notification_settings n on n.user_id = s.user_id
  cross join lateral (values
    ('deadline_3', x.registration_deadline, interval '3 days', interval '1 day', 'بقي 3 أيام على انتهاء التسجيل', '3 days left to register'),
    ('deadline_1', x.registration_deadline, interval '1 day', interval '0', 'ينتهي التسجيل خلال يوم', 'Registration closes within a day'),
    ('starts_1', x.starts_at, interval '1 day', interval '0', 'تبدأ خلال يوم', 'Starts within a day')) k(kind, at, before, until, t_ar, t_en)
  where x.status = 'published' and n.reminders_on and k.at > now() + k.until and k.at <= now() + k.before;

  -- Requests nobody has decided one day before the event.
  perform private.notify(a, 'review_reminder', 'فعالية غدًا ما زالت بانتظار الموافقة', 'Still waiting for approval, starts within a day',
    '«' || e.title_ar || '»', '"' || e.title_en || '"', 'review_event', e.id, 'review:' || e.id || ':' || e.starts_at)
  from public.events e cross join lateral private.club_admins(e.club_id) a
  where e.status = 'pending' and e.starts_at > now() and e.starts_at <= now() + interval '1 day';
  perform private.notify(a, 'review_reminder', 'اقتراح خارجي ما زال بانتظار الموافقة', 'An outside suggestion is still waiting',
    '«' || x.title_ar || '»', '"' || x.title_en || '"', 'review_external', x.id, 'review_ext:' || x.id || ':' || x.starts_at)
  from public.external_events x cross join lateral private.external_admins(x) a
  where x.status = 'pending' and x.starts_at > now() and x.starts_at <= now() + interval '1 day';
end $$;

-- Calls the push function when its address is set (see docs/founder/SETUP.md).
create extension if not exists pg_net with schema extensions;
create function private.call_push() returns void
language plpgsql security definer set search_path = '' as $$
begin
  if private.setting('push_url') is null or not exists (select 1 from public.notifications where push_sent_at is null and created_at > now() - interval '1 day') then return; end if;
  perform net.http_post(url := private.setting('push_url'), body := '{}'::jsonb,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-push-secret', private.setting('push_secret')));
end $$;

create extension if not exists pg_cron with schema pg_catalog;
select cron.schedule('campus-jobs', '*/5 * * * *', 'select private.run_jobs()');
select cron.schedule('campus-push', '10 seconds', 'select private.call_push()');

-- ---------- Live updates ----------
alter publication supabase_realtime add table public.notifications, public.channel_posts, public.attendance, public.registrations;

-- ---------- Who may call what ----------
revoke execute on all functions in schema public, private from public, anon, authenticated;
grant usage on schema private to authenticated;
grant execute on function private.was_published(uuid), private.owns_attendance(uuid), private.folder_uuid(text), private.saved_by_me(uuid) to authenticated;
grant execute on function
  public.is_super_admin(), public.is_any_admin(), public.can_manage_faculty(uuid), public.can_manage_club(uuid), public.is_club_organizer(uuid),
  public.can_run_club(uuid), public.can_run_event(uuid), public.is_channel_member(uuid), public.can_post_in_channel(uuid), public.can_save_absence(uuid),
  public.can_edit_external(public.external_events), public.delete_channel_post(uuid), public.unread_channels(), public.register_device(text, text), public.unregister_device(text),
  public.registered_count(public.events), public.submit_event(uuid), public.review_event(uuid, boolean, int, boolean, text),
  public.set_event_points(uuid, int, boolean), public.cancel_event(uuid), public.register_for_event(uuid, text), public.cancel_registration(uuid),
  public.event_roster(uuid), public.simplify(text), public.search_events(text, text, uuid, uuid, timestamptz, timestamptz),
  public.search_external_events(text, text, text, boolean, boolean), public.issue_check_in_token(uuid), public.check_in(text, double precision, double precision),
  public.manual_check_in(uuid, text, text), public.reverse_points(uuid, text), public.review_external(uuid, boolean, text), public.remove_external(uuid),
  public.resolve_reports(uuid), public.set_club_leader(uuid, text, text), public.remove_club_leader(uuid, text), public.club_leaders(uuid),
  public.grant_faculty_admin(text, uuid), public.revoke_faculty_admin(uuid), public.list_faculty_admins(), public.remove_staff(text), public.delete_account()
  to authenticated;
grant execute on function public.claim_push_batch(int), public.drop_device_token(text) to service_role;
grant usage on schema public to supabase_auth_admin;
grant execute on function public.before_user_created(jsonb) to supabase_auth_admin;
