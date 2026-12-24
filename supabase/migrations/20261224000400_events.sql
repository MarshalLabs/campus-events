-- Event life cycle, registration and seats.

create function private.guard_club() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then return new; end if;
  if not public.can_manage_club(old.id) and (new.name_ar, new.name_en, new.is_active) is distinct from (old.name_ar, old.name_en, old.is_active) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if new.faculty_id is distinct from old.faculty_id and not public.is_super_admin() then
    raise exception 'only_super_admin_moves_clubs' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger guard_club before update on public.clubs for each row execute function private.guard_club();

create function private.registered_total(p_event uuid) returns int
language sql stable security definer set search_path = '' as
$$ select count(*)::int from public.registrations where event_id = p_event and status = 'registered' $$;

-- Shown as a field on events, so students see seats left without seeing names.
create function public.registered_count(e public.events) returns int
language sql stable security definer set search_path = '' as
$$ select case when e.published_at is not null then private.registered_total(e.id) else 0 end $$;

create function private.prepare_event() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    new.faculty_id := coalesce(new.faculty_id, (select faculty_id from public.clubs where id = new.club_id));
    new.check_in_opens_at := coalesce(new.check_in_opens_at, new.starts_at - interval '30 minutes');
    new.check_in_closes_at := coalesce(new.check_in_closes_at, new.ends_at);
    return new;
  end if;
  -- Deleting an account only clears the creator. That must work on closed events too.
  if new.created_by is null and old.created_by is not null and to_jsonb(new) - 'created_by' = to_jsonb(old) - 'created_by' then return new; end if;
  -- After approval, an organizer changes only the time, place, texts and seats. The rest was part of the approval.
  if old.status = 'published' and auth.uid() is not null and not public.can_manage_club(old.club_id) and
     (new.faculty_id, new.type, new.registration_url, new.allows_walk_ins, new.check_in_radius_m, new.check_in_opens_at, new.check_in_closes_at) is distinct from
     (old.faculty_id, old.type, old.registration_url, old.allows_walk_ins, old.check_in_radius_m, old.check_in_opens_at, old.check_in_closes_at) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  -- Moving the event moves its check-in window too, unless that was set in the same change.
  if new.starts_at is distinct from old.starts_at and new.check_in_opens_at = old.check_in_opens_at then
    new.check_in_opens_at := old.check_in_opens_at + (new.starts_at - old.starts_at);
  end if;
  if new.ends_at is distinct from old.ends_at and new.check_in_closes_at = old.check_in_closes_at then
    new.check_in_closes_at := old.check_in_closes_at + (new.ends_at - old.ends_at);
  end if;
  if new.status = old.status and old.status in ('completed', 'cancelled') then
    raise exception 'event_is_closed' using errcode = 'P0001';
  end if;
  if old.status = 'published' then
    if new.capacity is not null and new.capacity is distinct from old.capacity and new.capacity < private.registered_total(old.id) then
      raise exception 'capacity_below_registered' using errcode = 'P0001';
    end if;
    if new.starts_at is distinct from old.starts_at and exists (select 1 from public.attendance where event_id = old.id) then
      raise exception 'event_has_attendance' using errcode = 'P0001';
    end if;
    -- Switching between in-app and Google Form registration would strand people already registered.
    if (new.registration_url is null) <> (old.registration_url is null) and private.registered_total(old.id) > 0 then
      raise exception 'registration_type_locked' using errcode = 'P0001';
    end if;
    if new.points is distinct from old.points and now() >= old.check_in_opens_at then
      raise exception 'points_locked' using errcode = 'P0001';
    end if;
  end if;
  return new;
end $$;
create trigger prepare_event before insert or update on public.events for each row execute function private.prepare_event();

create function private.promote_waitlist(p_event uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare e public.events; r public.registrations;
begin
  select * into e from public.events where id = p_event for update;
  if e.status <> 'published' or e.ends_at <= now() then return; end if;
  while e.capacity is null or private.registered_total(e.id) < e.capacity loop
    select * into r from public.registrations where event_id = e.id and status = 'waitlisted' order by status_changed_at, id limit 1;
    exit when r.id is null;
    update public.registrations set status = 'registered', status_changed_at = clock_timestamp() where id = r.id;
    perform private.notify(r.user_id, 'waitlist_promoted', 'توفّر لك مقعد', 'You have a seat',
      'أصبحت مسجّلًا في «' || e.title_ar || '».', 'You are now registered for "' || e.title_en || '".', 'event', e.id);
  end loop;
end $$;

-- Tells everyone affected, posts the alert in the channel, and resets absence ticks.
create function private.event_changed(e public.events, p_kind text) returns void
language plpgsql security definer set search_path = '' as $$
declare u record; b_ar text; b_en text; t_ar text; t_en text; loc_ar text; loc_en text;
begin
  select l.name_ar, l.name_en into loc_ar, loc_en from public.locations l where l.id = e.location_id;
  select coalesce(b.name || coalesce('، ' || loc_ar, ''), loc_ar), coalesce(b.name || coalesce(', ' || loc_en, ''), loc_en)
    into loc_ar, loc_en from (select 1) one left join public.event_booths b on b.event_id = e.id;
  case p_kind
    when 'cancelled' then
      t_ar := 'أُلغيت الفعالية'; t_en := 'Event cancelled';
      b_ar := 'أُلغيت «' || e.title_ar || '».'; b_en := '"' || e.title_en || '" is cancelled.';
    when 'time_changed' then
      t_ar := 'تغيّر موعد الفعالية'; t_en := 'New event time';
      b_ar := 'الموعد الجديد لـ«' || e.title_ar || '»: ' || private.when_ar(e.starts_at); b_en := 'New time for "' || e.title_en || '": ' || private.when_ar(e.starts_at);
    when 'place_changed' then
      t_ar := 'تغيّر مكان الفعالية'; t_en := 'New event place';
      b_ar := 'المكان الجديد لـ«' || e.title_ar || '»: ' || coalesce(loc_ar, ''); b_en := 'New place for "' || e.title_en || '": ' || coalesce(loc_en, '');
    else
      t_ar := 'تغيّر موعد الفعالية ومكانها'; t_en := 'New event time and place';
      b_ar := '«' || e.title_ar || '»: ' || private.when_ar(e.starts_at) || '، ' || coalesce(loc_ar, ''); b_en := '"' || e.title_en || '": ' || private.when_ar(e.starts_at) || ', ' || coalesce(loc_en, '');
  end case;
  insert into public.channel_posts (event_id, author_id, kind, body, system_kind)
  values (e.id, (select id from public.profiles where id = auth.uid()), 'alert', b_ar || E'\n' || b_en, p_kind);
  for u in select user_id from public.registrations where event_id = e.id and status in ('registered', 'waitlisted') loop
    perform private.notify(u.user_id, case p_kind when 'cancelled' then 'event_cancelled' else 'event_changed' end, t_ar, t_en, b_ar, b_en, 'event', e.id);
  end loop;
end $$;

create function private.after_event_update() returns trigger
language plpgsql security definer set search_path = '' as $$
declare moved boolean; placed boolean; u uuid;
begin
  if old.status <> 'published' or new.status <> 'published' then return new; end if;
  moved := (new.starts_at, new.ends_at) is distinct from (old.starts_at, old.ends_at);
  placed := new.location_id is distinct from old.location_id;
  if moved or placed then
    perform private.event_changed(new, case when moved and placed then 'time_place_changed' when moved then 'time_changed' else 'place_changed' end);
  end if;
  if moved then
    for u in update public.absence_forms set form_submitted_at = null where event_id = new.id and form_submitted_at is not null returning user_id loop
      perform private.notify(u, 'absence_redo', 'راجع نموذج الغياب', 'Check the absence form',
        'تغيّر موعد «' || new.title_ar || '». قد تحتاج إلى تعبئة النموذج الورقي من جديد.',
        'The time of "' || new.title_en || '" changed. You may need to fill in the paper form again.', 'absence', new.id,
        'absence:' || new.id || ':' || new.starts_at || ':' || new.ends_at);
    end loop;
  end if;
  if new.capacity is distinct from old.capacity then perform private.promote_waitlist(new.id); end if;
  if (moved or placed or (new.capacity, new.description_ar, new.description_en, new.title_ar, new.title_en) is distinct from
      (old.capacity, old.description_ar, old.description_en, old.title_ar, old.title_en)) and public.is_club_organizer(new.club_id) then
    perform private.notify(a, 'event_edited', 'عدّل النادي فعالية منشورة', 'A published event was edited',
      '«' || new.title_ar || '»', '"' || new.title_en || '"', 'organizer_event', new.id) from private.club_admins(new.club_id) a;
  end if;
  return new;
end $$;
create trigger after_event_update after update on public.events for each row execute function private.after_event_update();

create function private.after_booth_change() returns trigger
language plpgsql security definer set search_path = '' as $$
declare e public.events; ev uuid := coalesce(new.event_id, old.event_id);
begin
  if tg_op = 'UPDATE' and (new.lat, new.lng, new.name) is not distinct from (old.lat, old.lng, old.name) then return new; end if;
  select * into e from public.events where id = ev;
  if e.status = 'published' then perform private.event_changed(e, 'place_changed'); end if;
  return new;
end $$;
create trigger after_booth_change after insert or update or delete on public.event_booths for each row execute function private.after_booth_change();

create function public.submit_event(p_event uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare e public.events;
begin
  select * into e from public.events where id = p_event for update;
  if e.id is null or not public.can_run_club(e.club_id) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if e.status not in ('draft', 'rejected') then raise exception 'wrong_status'; end if;
  if e.location_id is null and not exists (select 1 from public.event_booths where event_id = e.id) then raise exception 'place_required'; end if;
  if e.faculty_id is null then raise exception 'faculty_required'; end if;
  if e.starts_at <= now() then raise exception 'event_in_past'; end if;
  update public.events set status = 'pending', rejection_reason = null where id = e.id;
  perform private.notify(a, 'review_event', 'فعالية بانتظار الموافقة', 'An event is waiting for approval',
    '«' || e.title_ar || '»', '"' || e.title_en || '"', 'review_event', e.id) from private.club_admins(e.club_id) a;
end $$;

create function public.review_event(p_event uuid, p_approve boolean, p_points int default null, p_excuses_absence boolean default false, p_reason text default null) returns void
language plpgsql security definer set search_path = '' as $$
declare e public.events;
begin
  select * into e from public.events where id = p_event for update;
  if e.id is null or not public.can_manage_club(e.club_id) then raise exception 'not_allowed' using errcode = '42501'; end if;
  -- Even an admin cannot approve an event of a club they lead.
  if exists (select 1 from public.club_members where club_id = e.club_id and user_id = auth.uid()) then
    raise exception 'cannot_review_own_event' using errcode = '42501';
  end if;
  if e.status <> 'pending' then raise exception 'wrong_status'; end if;
  if p_approve then
    if p_points is null or p_points < 0 then raise exception 'points_required'; end if;
    if e.ends_at <= now() then raise exception 'event_in_past'; end if;
    update public.events set status = 'published', published_at = now(), points = p_points, excuses_absence = coalesce(p_excuses_absence, false) where id = e.id;
    perform private.notify(l, 'event_approved', 'تمت الموافقة على الفعالية', 'Event approved',
      '«' || e.title_ar || '» منشورة الآن.', '"' || e.title_en || '" is now published.', 'organizer_event', e.id) from private.club_leaders(e.club_id) l;
  else
    if coalesce(trim(p_reason), '') = '' then raise exception 'reason_required'; end if;
    update public.events set status = 'rejected', rejection_reason = trim(p_reason) where id = e.id;
    perform private.notify(l, 'event_rejected', 'لم تتم الموافقة على الفعالية', 'Event not approved',
      '«' || e.title_ar || '»: ' || trim(p_reason), '"' || e.title_en || '": ' || trim(p_reason), 'organizer_event', e.id) from private.club_leaders(e.club_id) l;
  end if;
  perform private.audit(case when p_approve then 'approve_event' else 'reject_event' end, 'event', e.id, jsonb_build_object('points', p_points, 'reason', p_reason, 'excuses_absence', p_excuses_absence));
end $$;

create function public.set_event_points(p_event uuid, p_points int, p_excuses_absence boolean) returns void
language plpgsql security definer set search_path = '' as $$
declare e public.events;
begin
  select * into e from public.events where id = p_event for update;
  if e.id is null or not public.can_manage_club(e.club_id)
     or exists (select 1 from public.club_members where club_id = e.club_id and user_id = auth.uid()) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_points is null or p_points < 0 then raise exception 'points_required'; end if;
  update public.events set points = p_points, excuses_absence = p_excuses_absence where id = e.id;
  perform private.audit('set_points', 'event', e.id, jsonb_build_object('from', e.points, 'to', p_points, 'excuses_absence', p_excuses_absence));
end $$;

create function public.cancel_event(p_event uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare e public.events;
begin
  select * into e from public.events where id = p_event for update;
  if e.id is null or not public.can_run_club(e.club_id) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if e.status in ('completed', 'cancelled') or e.ends_at <= now() then raise exception 'event_is_closed'; end if;
  if exists (select 1 from public.attendance where event_id = e.id) then raise exception 'event_has_attendance'; end if;
  update public.events set status = 'cancelled' where id = e.id;
  if e.published_at is not null then perform private.event_changed(e, 'cancelled'); end if;
  perform private.audit('cancel_event', 'event', e.id);
end $$;

create function public.register_for_event(p_event uuid, p_source text default 'app') returns text
language plpgsql security definer set search_path = '' as $$
declare e public.events; p public.profiles; r public.registrations; result text;
begin
  select * into p from public.profiles where id = auth.uid();
  if p.student_number is null then raise exception 'students_only' using errcode = '42501'; end if;
  if p.full_name is null or p.faculty_id is null then raise exception 'profile_incomplete'; end if;
  -- The lock makes students queue here, so two of them cannot take the last seat.
  select * into e from public.events where id = p_event for update;
  if e.id is null or e.status <> 'published' then raise exception 'event_not_open'; end if;
  if e.ends_at <= now() then raise exception 'event_ended'; end if;
  if (p_source = 'external') <> (e.registration_url is not null) or p_source not in ('app', 'external') then raise exception 'wrong_source'; end if;
  select * into r from public.registrations where event_id = e.id and user_id = p.id;
  if r.status in ('registered', 'waitlisted') then return r.status; end if;
  result := case when p_source = 'app' and e.capacity is not null and private.registered_total(e.id) >= e.capacity then 'waitlisted' else 'registered' end;
  insert into public.registrations (event_id, user_id, source, status) values (e.id, p.id, p_source, result)
  on conflict (event_id, user_id) do update set source = excluded.source, status = excluded.status, status_changed_at = clock_timestamp();
  if result = 'registered' then
    perform private.notify(p.id, 'registration_confirmed', 'تم تسجيلك', 'You are registered',
      '«' || e.title_ar || '»، ' || private.when_ar(e.starts_at), '"' || e.title_en || '", ' || private.when_ar(e.starts_at), 'event', e.id);
  end if;
  return result;
end $$;

create function public.cancel_registration(p_event uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform 1 from public.events where id = p_event for update;
  if exists (select 1 from public.attendance where event_id = p_event and user_id = auth.uid()) then raise exception 'already_attended'; end if;
  update public.registrations set status = 'cancelled', status_changed_at = clock_timestamp()
    where event_id = p_event and user_id = auth.uid() and status <> 'cancelled';
  if not found then raise exception 'not_registered'; end if;
  perform private.promote_waitlist(p_event);
end $$;

-- Names and numbers only, and only for the people running this event.
create function public.event_roster(p_event uuid)
returns table (user_id uuid, full_name text, student_number text, status text, source text, registered_at timestamptz,
               attendance_id uuid, checked_in_at timestamptz, method text, reason text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.can_run_event(p_event) then raise exception 'not_allowed' using errcode = '42501'; end if;
  return query
    select p.id, p.full_name, p.student_number, coalesce(r.status, 'walk_in'), r.source, r.created_at, a.id, a.checked_in_at, a.method, a.reason
    from public.profiles p
    left join public.registrations r on r.user_id = p.id and r.event_id = p_event and r.status <> 'cancelled'
    left join public.attendance a on a.user_id = p.id and a.event_id = p_event
    where r.id is not null or a.id is not null
    order by p.full_name;
end $$;

-- ---------- Search ----------
-- Arabic spelling varies (أ/ا, ة/ه, ى/ي), so both sides are simplified before comparing.
create function public.simplify(t text) returns text
language sql immutable set search_path = '' as $$
  select translate(regexp_replace(lower(coalesce(t, '')), '[\u064B-\u0652\u0640]', '', 'g'), 'أإآٱةىؤئ', 'ااااهيوي')
$$;

create function public.search_events(p_query text default null, p_type text default null, p_club uuid default null, p_faculty uuid default null,
  p_from timestamptz default null, p_to timestamptz default null) returns setof public.events
language sql stable set search_path = '' as $$
  select e.* from public.events e join public.clubs c on c.id = e.club_id
  where e.status = 'published' and e.ends_at > now()
    and (coalesce(trim(p_query), '') = '' or position(public.simplify(trim(p_query)) in
         public.simplify(concat_ws(' ', e.title_ar, e.title_en, e.description_ar, e.description_en, c.name_ar, c.name_en))) > 0)
    and (p_type is null or e.type = p_type) and (p_club is null or e.club_id = p_club) and (p_faculty is null or e.faculty_id = p_faculty)
    and (p_from is null or e.ends_at >= p_from) and (p_to is null or e.starts_at < p_to)
  order by e.starts_at limit 200
$$;

create function public.search_external_events(p_query text default null, p_type text default null, p_field text default null,
  p_free boolean default null, p_online boolean default null) returns setof public.external_events
language sql stable set search_path = '' as $$
  select x.* from public.external_events x
  where x.status = 'published' and x.ends_at > now()
    and (coalesce(trim(p_query), '') = '' or position(public.simplify(trim(p_query)) in
         public.simplify(concat_ws(' ', x.title_ar, x.title_en, x.description_ar, x.description_en, x.organizer_name, x.city))) > 0)
    and (p_type is null or x.type = p_type) and (p_field is null or x.field = p_field)
    and (p_free is null or (x.fee = 0) = p_free) and (p_online is null or x.is_online = p_online)
  order by (x.registration_deadline < now()), x.registration_deadline limit 200
$$;
