begin;
\ir helpers.psql
select plan(23);
\set b1 '''b0000000-0000-4000-8000-000000000001'''
create function pg_temp.add(who int, club text, url text) returns text language sql as $$
  select pg_temp.as_user(who, format($f$ insert into external_events (title_ar, title_en, type, organizer_name, starts_at, ends_at, registration_deadline, is_online, official_url, suggested_by_club_id)
    values ('خارجية', 'Outside', 'workshop', 'Org', now() + interval '9 days', now() + interval '10 days', now() + interval '20 hours', true, %L, %L) $f$, url, club)) $$;

select ok(pg_temp.denied(pg_temp.add(11, null, 'https://a.example.com')), 'a student cannot add one');
select ok(pg_temp.denied(pg_temp.add(21, null, 'https://a.example.com')), 'a president cannot publish directly');
select ok(pg_temp.denied(pg_temp.add(21, 'c0000000-0000-4000-8000-000000000002', 'https://a.example.com')), 'or suggest for another club');
select is(pg_temp.add(21, 'c0000000-0000-4000-8000-000000000001', 'https://a.example.com'), '1 rows', 'a president suggests');
select is((select status from external_events where official_url = 'https://a.example.com'), 'pending', 'it waits for approval');
select is(pg_temp.as_user(11, $$ select count(*) from external_events where status = 'pending' $$), '0', 'students cannot see suggestions');
select is((select string_agg(user_id::text, ',') from notifications where type = 'review_external'), pg_temp.u(2)::text, 'the IT admin is asked');
select ok(pg_temp.denied(pg_temp.as_user(3, $$ select review_external((select id from external_events where official_url = 'https://a.example.com'), true) $$)), 'another faculty cannot approve');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ select review_external((select id from external_events where official_url = 'https://a.example.com'), true) $$)), 'the president cannot approve');
select is(pg_temp.as_user(2, $$ select review_external((select id from external_events where official_url = 'https://a.example.com'), true) $$), '', 'the IT admin approves');
select is(pg_temp.as_user(11, $$ select count(*) from external_events where official_url = 'https://a.example.com' $$), '1', 'now students see it');
select is(pg_temp.add(2, null, 'https://b.example.com'), '1 rows', 'an admin publishes directly');
select ok(pg_temp.add(2, null, 'http://c.example.com') like 'ERR%check constraint%', 'http links are refused');
select ok(pg_temp.add(2, null, 'https://b.example.com') like 'ERR%duplicate%', 'the same link is refused twice');
select ok(pg_temp.denied(pg_temp.as_user(3, $$ update external_events set title_en = 'mine' where official_url = 'https://b.example.com' $$)), 'an admin cannot edit another admin''s post');

-- Never attendance or points
select ok(pg_temp.as_user(11, format('select check_in(%L)', private.make_token(:b1::uuid, now() + interval '30 seconds'))) = 'ERR: event_not_open', 'even a signed token cannot check in to an outside event');
select is(pg_temp.as_user(11, 'select register_for_event(''b0000000-0000-4000-8000-000000000001'')'), 'ERR: event_not_open', 'or register in the app');

-- Saving and reminders
select is(pg_temp.as_user(11, $$ insert into saved_external_events (external_event_id) select id from external_events where official_url = 'https://b.example.com' $$), '1 rows', 'student saves');
select private.run_jobs(); select private.run_jobs();
select is((select count(*)::int from notifications where user_id = pg_temp.u(11) and type = 'external_deadline_1'), 1, 'deadline reminder is sent once');
-- Reporting
select is(pg_temp.as_user(11, 'insert into external_event_reports (external_event_id, reason) values (''b0000000-0000-4000-8000-000000000001'', ''رابط مشبوه'')'), '1 rows', 'student reports');
select ok(pg_temp.as_user(11, 'insert into external_event_reports (external_event_id, reason) values (''b0000000-0000-4000-8000-000000000001'', ''again'')') like 'ERR%duplicate%', 'once per listing');
select is((select count(*)::int from notifications where type = 'external_reported' and user_id = pg_temp.u(1)), 1, 'the super admin is told');
-- Every table is locked down
select is((select count(*)::int from pg_class c where relnamespace = 'public'::regnamespace and relkind = 'r' and (not relrowsecurity or has_table_privilege('anon', c.oid, 'select'))), 0, 'RLS is on everywhere and visitors read nothing');
select * from finish();
rollback;
