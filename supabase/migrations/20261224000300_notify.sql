-- Notifications: one place that writes them, in the reader's language.
create function private.audit(p_action text, p_type text, p_id uuid, p_details jsonb default '{}') returns void
language sql security definer set search_path = '' as $$
  insert into public.audit_log (actor_id, action, entity_type, entity_id, details)
  values ((select id from public.profiles where id = auth.uid()), p_action, p_type, p_id, p_details)
$$;

create function private.notify(p_user uuid, p_type text, title_ar text, title_en text, body_ar text, body_en text,
  p_target_type text, p_target uuid, p_dedupe text default null) returns void
language sql security definer set search_path = '' as $$
  insert into public.notifications (user_id, type, title, body, target_type, target_id, dedupe_key)
  select p.id, p_type, case p.locale when 'en' then title_en else title_ar end,
         case p.locale when 'en' then body_en else body_ar end, p_target_type, p_target, p_dedupe
  from public.profiles p where p.id = p_user
  on conflict (user_id, dedupe_key) do nothing
$$;

create function private.when_ar(t timestamptz) returns text language sql stable set search_path = '' as
$$ select to_char(t at time zone 'Asia/Amman', 'DD/MM/YYYY HH24:MI') $$;

-- Admins of the club's faculty; the super admins when there are none.
create function private.club_admins(p_club uuid) returns setof uuid
language sql stable security definer set search_path = '' as $$
  with fa as (select r.user_id from public.user_roles r join public.clubs c on c.faculty_id = r.faculty_id
              where c.id = p_club and r.role = 'faculty_admin')
  select user_id from fa union
  select user_id from public.user_roles where role = 'super_admin' and not exists (select 1 from fa)
$$;

create function private.club_leaders(p_club uuid) returns setof uuid
language sql stable security definer set search_path = '' as
$$ select user_id from public.club_members where club_id = p_club $$;

create function private.external_admins(x public.external_events) returns setof uuid
language sql stable security definer set search_path = '' as $$
  select private.club_admins(x.suggested_by_club_id) where x.suggested_by_club_id is not null
  union select user_id from public.user_roles where x.suggested_by_club_id is null and (user_id = x.created_by or role = 'super_admin')
$$;

-- ---------- Channel posts ----------
create function private.stamp_post() returns trigger language plpgsql set search_path = '' as $$
begin
  if new.body is distinct from old.body or new.link_url is distinct from old.link_url then new.edited_at := now(); end if;
  return new;
end $$;
create trigger stamp_post before update on public.channel_posts for each row execute function private.stamp_post();

create function private.announce_post() returns trigger
language plpgsql security definer set search_path = '' as $$
declare e public.events; u uuid;
begin
  -- Automatic posts are announced by the event change itself.
  if new.system_kind is not null then return new; end if;
  select * into e from public.events where id = new.event_id;
  for u in
    select m.user_id from (
      select user_id from public.registrations where event_id = e.id and status = 'registered'
      union select user_id from public.attendance where event_id = e.id) m
    left join public.channel_member_state s on s.event_id = e.id and s.user_id = m.user_id
    left join public.notification_settings n on n.user_id = m.user_id
    where m.user_id is distinct from new.author_id
      and (new.kind = 'alert' or (not coalesce(s.is_muted, false) and coalesce(n.channel_messages_on, true)))
  loop
    perform private.notify(u, 'channel_' || new.kind,
      case new.kind when 'alert' then 'تنبيه: ' else '' end || e.title_ar,
      case new.kind when 'alert' then 'Alert: ' else '' end || e.title_en,
      left(new.body, 180), left(new.body, 180), 'channel', e.id);
  end loop;
  return new;
end $$;
create trigger announce_post after insert on public.channel_posts for each row execute function private.announce_post();

create function public.delete_channel_post(p_post uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare p public.channel_posts;
begin
  select * into p from public.channel_posts where id = p_post and deleted_at is null;
  if p.id is null or not public.can_post_in_channel(p.event_id) then raise exception 'not_allowed' using errcode = '42501'; end if;
  update public.channel_posts set deleted_at = now(), is_pinned = false where id = p_post;
  perform private.audit('delete_post', 'channel_post', p_post, jsonb_build_object('event_id', p.event_id));
end $$;

create function public.unread_channels() returns table (event_id uuid, unread bigint)
language sql stable security definer set search_path = '' as $$
  select r.event_id, count(p.id)
  from (select event_id from public.registrations where user_id = auth.uid() and status = 'registered'
        union select event_id from public.attendance where user_id = auth.uid()) r
  left join public.channel_member_state s on s.event_id = r.event_id and s.user_id = auth.uid()
  join public.channel_posts p on p.event_id = r.event_id and p.deleted_at is null
    and p.author_id is distinct from auth.uid() and p.created_at > coalesce(s.last_read_at, '-infinity')
  group by r.event_id
$$;

-- ---------- Push ----------
create function public.register_device(p_token text, p_platform text) returns void
language sql security definer set search_path = '' as $$
  insert into public.device_tokens (user_id, token, platform) values (auth.uid(), p_token, p_platform)
  on conflict (token) do update set user_id = excluded.user_id, platform = excluded.platform
$$;

create function public.unregister_device(p_token text) returns void
language sql security definer set search_path = '' as $$ delete from public.device_tokens where token = p_token and user_id = auth.uid() $$;

-- For the push-dispatch function only (service role). Claims rows so that two runs never send twice.
create function public.claim_push_batch(p_limit int default 100)
returns table (notification_id uuid, token text, title text, body text, target_type text, target_id uuid)
language sql security definer set search_path = '' as $$
  with claimed as (
    update public.notifications n set push_sent_at = now()
    where n.id in (select id from public.notifications where push_sent_at is null and created_at > now() - interval '1 day'
                   order by created_at limit p_limit for update skip locked)
    returning n.*)
  select c.id, d.token, c.title, c.body, c.target_type, c.target_id
  from claimed c join public.device_tokens d on d.user_id = c.user_id
$$;
create function public.drop_device_token(p_token text) returns void
language sql security definer set search_path = '' as $$ delete from public.device_tokens where token = p_token $$;
