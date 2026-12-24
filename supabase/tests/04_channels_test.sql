begin;
\ir helpers.psql
select plan(30);
\set post 'insert into channel_posts (event_id, kind, body) values (pg_temp.e(2), '
select ok(pg_temp.denied(pg_temp.as_user(12, $$ insert into channel_posts (event_id, kind, body) values (pg_temp.e(2), 'message', 'x') $$)), 'a student cannot post');
select ok(pg_temp.denied(pg_temp.as_user(2, $$ insert into channel_posts (event_id, kind, body) values (pg_temp.e(3), 'message', 'x') $$)), 'IT admin cannot post in an Arts channel');
select is(pg_temp.as_user(11, $$ select count(*) from channel_posts $$), '0', 'someone who has not joined reads nothing');
select is(pg_temp.as_user(12, $$ select count(*) from channel_posts where event_id = pg_temp.e(2) $$), '1', 'a registered student reads');
select is(pg_temp.as_user(2, $$ select count(*) from channel_posts where event_id = pg_temp.e(2) $$), '1', 'the club''s admin reads');

-- Muting
select is(pg_temp.as_user(12, $$ insert into channel_member_state (event_id, is_muted) values (pg_temp.e(2), true) $$), '1 rows', 'student mutes');
select is(pg_temp.as_user(21, $$ insert into channel_posts (event_id, kind, body) values (pg_temp.e(2), 'message', 'رسالة') $$), '1 rows', 'president posts a message');
select is((select count(*)::int from notifications where user_id = pg_temp.u(12) and type = 'channel_message'), 0, 'muted: no notification for a message');
select is(pg_temp.as_user(21, $$ insert into channel_posts (event_id, kind, body) values (pg_temp.e(2), 'alert', 'تنبيه') $$), '1 rows', 'president posts an alert');
select is((select count(*)::int from notifications where user_id = pg_temp.u(12) and type = 'channel_alert'), 1, 'muted: the alert still arrives');
select is(pg_temp.as_user(12, $$ select unread from unread_channels() $$), '3', 'unread count');

-- Edit and delete
select is(pg_temp.as_user(21, $$ update channel_posts set body = 'معدّل' where kind = 'alert' and event_id = pg_temp.e(2) $$), '1 rows', 'president edits');
select isnt((select edited_at from channel_posts where kind = 'alert' and event_id = pg_temp.e(2)), null, 'the post is marked edited');
select ok(pg_temp.denied(pg_temp.as_user(12, $$ select delete_channel_post(id) from channel_posts limit 1 $$)), 'a student cannot delete');
select is(pg_temp.as_user(2, $$ select delete_channel_post(id) from channel_posts where kind = 'alert' and event_id = pg_temp.e(2) $$), '', 'the admin can');
select is(pg_temp.as_user(12, $$ select count(*) from channel_posts where kind = 'alert' $$), '0', 'and it is gone for students');

-- Changes
insert into absence_forms (user_id, event_id, course_name, course_number, doctor_name, form_submitted_at) values (pg_temp.u(12), pg_temp.e(2), 'x', '1', 'x', now());
select is(pg_temp.as_user(21, $$ update events set starts_at = starts_at + interval '1 hour', ends_at = ends_at + interval '1 hour' where id = pg_temp.e(2) $$), '1 rows', 'president moves the event');
select is((select count(*)::int from notifications where user_id = pg_temp.u(12) and type = 'event_changed'), 1, 'the student is told once');
select is((select form_submitted_at from absence_forms where user_id = pg_temp.u(12)), null, 'the absence tick is cleared');
select is((select count(*)::int from notifications where user_id = pg_temp.u(12) and type = 'absence_redo'), 1, 'and the student is told why');
select is((select system_kind from channel_posts where event_id = pg_temp.e(2) and system_kind is not null), 'time_changed', 'an alert is in the channel');
select is((select count(*)::int from notifications where user_id = pg_temp.u(2) and type = 'event_edited'), 1, 'the faculty admin is told');
select is((select check_in_opens_at from events where id = pg_temp.e(2)), (select starts_at - interval '30 minutes' from events where id = pg_temp.e(2)), 'the check-in window moved too');

-- Leaving
select is(pg_temp.as_user(12, $$ select cancel_registration(pg_temp.e(2)) $$), '', 'student cancels');
select is(pg_temp.as_user(12, $$ select count(*) from channel_posts $$), '0', 'and loses the channel');

-- Reminders
insert into registrations (event_id, user_id, source, status, status_changed_at) values (pg_temp.e(2), pg_temp.u(13), 'app', 'registered', now() - interval '5 days');
update events set starts_at = now() + interval '50 minutes', ends_at = now() + interval '3 hours' where id = pg_temp.e(2);
select private.run_jobs(); select private.run_jobs();
select is((select count(*)::int from notifications where user_id = pg_temp.u(13) and type = 'reminder_hour'), 1, 'hour reminder is sent once, even if the job runs twice');
update events set starts_at = now() + interval '20 hours', ends_at = now() + interval '22 hours' where id = pg_temp.e(2);
select private.run_jobs();
select is((select count(*)::int from notifications where user_id = pg_temp.u(13) and type = 'reminder_day'), 1, 'day reminder is sent');
delete from notifications; update notification_settings set reminders_on = false where user_id = pg_temp.u(13);
select private.run_jobs();
select is((select count(*)::int from notifications where user_id = pg_temp.u(13)), 0, 'no reminders when they are off');
update events set starts_at = now() + interval '30 hours', ends_at = now() + interval '32 hours' where id = pg_temp.e(2);
select is((select count(*)::int from notifications where user_id = pg_temp.u(13) and type = 'event_changed'), 1, 'changes still arrive');
update events set starts_at = now() - interval '3 hours', ends_at = now() - interval '1 hour' where id = pg_temp.e(3);
select private.run_jobs();
select is((select status from events where id = pg_temp.e(3)), 'completed', 'finished events are completed');
select * from finish();
rollback;
