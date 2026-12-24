begin;
\ir helpers.psql
select plan(49);
\set new_event 'insert into events (club_id, location_id, title_ar, title_en, type, starts_at, ends_at'

-- Creating
select is(pg_temp.as_user(21, $$ insert into events (club_id, location_id, title_ar, title_en, type, starts_at, ends_at) values ('c0000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', 'فعالية', 'Unit event', 'workshop', now() + interval '3 days', now() + interval '3 days 2 hours') $$), '1 rows', 'president creates a draft');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ insert into events (club_id, title_ar, title_en, type, starts_at, ends_at) values ('c0000000-0000-4000-8000-000000000002', 'فعالية', 'x event', 'workshop', now() + interval '3 days', now() + interval '4 days') $$)), 'president cannot create for another club');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ insert into events (club_id, title_ar, title_en, type, starts_at, ends_at, points) values ('c0000000-0000-4000-8000-000000000001', 'فعالية', 'x event', 'workshop', now() + interval '3 days', now() + interval '4 days', 99) $$)), 'organizer cannot set points on create');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update events set points = 99 where id = pg_temp.e(5) $$)), 'organizer cannot change points');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update events set excuses_absence = true where id = pg_temp.e(5) $$)), 'organizer cannot set the absence label');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update events set status = 'published' where id = pg_temp.e(5) $$)), 'organizer cannot publish by editing');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ select set_event_points(pg_temp.e(2), 99, true) $$)), 'organizer cannot call the points function');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update events set title_en = 'mine now' where id = pg_temp.e(3) $$)), 'organizer cannot edit another club''s event');

-- Visibility
select is(pg_temp.as_user(11, $$ select count(*) from events where status in ('draft', 'pending') $$), '0', 'students do not see drafts or requests');
select is(pg_temp.as_user(2, $$ select count(*) from events where id = pg_temp.e(6) $$), '0', 'IT admin cannot see an Arts draft');
select is(pg_temp.as_user(3, $$ select count(*) from events where id = pg_temp.e(6) $$), '1', 'Arts admin can see an Arts draft');

-- Approval
select ok(pg_temp.denied(pg_temp.as_user(21, $$ select review_event(pg_temp.e(5), true, 5) $$)), 'president cannot approve');
select ok(pg_temp.denied(pg_temp.as_user(3, $$ select review_event(pg_temp.e(5), true, 5) $$)), 'Arts admin cannot approve an IT event');
select ok(pg_temp.denied(pg_temp.as_user(3, $$ select set_event_points(pg_temp.e(2), 1, false) $$)), 'Arts admin cannot set IT points');
select ok(pg_temp.denied(pg_temp.as_user(3, $$ update events set title_en = 'mine now' where id = pg_temp.e(5) $$)), 'Arts admin cannot edit an IT event');
select is(pg_temp.as_user(2, $$ select review_event(pg_temp.e(5), true) $$), 'ERR: points_required', 'points are required to publish');
select is(pg_temp.as_user(2, $$ select review_event(pg_temp.e(5), false) $$), 'ERR: reason_required', 'a reason is required to reject');
insert into user_roles (user_id, role, faculty_id) values (pg_temp.u(21), 'faculty_admin', 'f0000000-0000-4000-8000-000000000006');
select is(pg_temp.as_user(21, $$ select review_event(pg_temp.e(5), true, 5) $$), 'ERR: cannot_review_own_event', 'a president who is also an admin cannot approve their own event');
delete from user_roles where user_id = pg_temp.u(21);
select is(pg_temp.as_user(2, $$ select review_event(pg_temp.e(5), true, 0, true) $$), '', 'IT admin approves, 0 points allowed');
select is((select status || excuses_absence::text from events where id = pg_temp.e(5)), 'publishedtrue', 'event is published with the label');
select is((select count(*)::int from notifications where type = 'event_approved' and target_id = pg_temp.e(5)), 2, 'president and deputy are told');

-- Submit
select is(pg_temp.as_user(31, $$ select submit_event(pg_temp.e(6)) $$), '', 'Arts president submits');
select is((select string_agg(user_id::text, ',') from notifications where type = 'review_event' and target_id = pg_temp.e(6)), pg_temp.u(3)::text, 'only the Arts admin is asked');
select is(pg_temp.as_user(3, $$ select review_event(pg_temp.e(6), false, p_reason => 'القاعة محجوزة') $$), '', 'reject with a reason');
select is((select rejection_reason from events where id = pg_temp.e(6)), 'القاعة محجوزة', 'the reason is saved');

-- Registration, seats and waitlist. Event 2 has 2 seats, one taken by student 12.
select is(pg_temp.as_user(11, $$ select register_for_event(pg_temp.e(2)) $$), 'registered', 'student takes the last seat');
select is(pg_temp.as_user(13, $$ select register_for_event(pg_temp.e(2)) $$), 'waitlisted', 'next student is waitlisted');
select is(pg_temp.as_user(13, $$ select registered_count(e) from events e where id = pg_temp.e(2) $$), '2', 'seat count is visible');
select is(pg_temp.as_user(13, $$ select count(*) from registrations $$), '1', 'other people''s registrations are not');
select ok(pg_temp.denied(pg_temp.as_user(13, $$ update registrations set status = 'registered' where user_id = auth.uid() $$)), 'student cannot jump the waitlist');
select is(pg_temp.as_user(21, $$ update events set capacity = 1 where id = pg_temp.e(2) $$), 'ERR: capacity_below_registered', 'capacity cannot go below registrations');
select is(pg_temp.as_user(11, $$ select cancel_registration(pg_temp.e(2)) $$), '', 'student cancels');
select is((select status from registrations where event_id = pg_temp.e(2) and user_id = pg_temp.u(13)), 'registered', 'first in line gets the seat');
select is((select title from notifications where user_id = pg_temp.u(13) and type = 'waitlist_promoted'), 'You have a seat', 'and is told in their language');
select is(pg_temp.as_user(11, $$ select register_for_event(pg_temp.e(4)) $$), 'ERR: wrong_source', 'a Google Form event cannot be joined in the app');
select is(pg_temp.as_user(11, $$ select register_for_event(pg_temp.e(4), 'external') $$), 'registered', 'it is saved after the student confirms');
select ok(pg_temp.denied(pg_temp.as_user(2, $$ select register_for_event(pg_temp.e(3)) $$)) or pg_temp.as_user(2, $$ select register_for_event(pg_temp.e(3)) $$) = 'ERR: students_only', 'staff do not register');

-- Roster
select is(pg_temp.as_user(21, $$ select count(*) from event_roster(pg_temp.e(2)) $$), '2', 'organizer sees the list');
select ok(pg_temp.denied(pg_temp.as_user(31, $$ select count(*) from event_roster(pg_temp.e(2)) $$)), 'another club does not');

-- Cancelling
select is(pg_temp.as_user(21, $$ select cancel_event(pg_temp.e(2)) $$), '', 'president cancels the event');
select is((select count(*)::int from notifications where type = 'event_cancelled' and target_id = pg_temp.e(2)), 2, 'everyone registered is told');
select is((select system_kind || kind from channel_posts where event_id = pg_temp.e(2) and system_kind is not null), 'cancelledalert', 'an alert is posted in the channel');
-- Search
select is(pg_temp.as_user(11, $$ select count(*) from search_events('الامن السيبراني') $$)::int > 0, true, 'search ignores hamza differences');
-- What approval covered stays fixed for organizers
update events set status = 'published', faculty_id = 'f0000000-0000-4000-8000-000000000006', points = 5, published_at = now(), allows_walk_ins = false where id = pg_temp.e(5);
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update events set allows_walk_ins = true where id = pg_temp.e(5) $$)), 'organizer cannot open a published event to walk-ins');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update events set check_in_closes_at = now() + interval '1 year' where id = pg_temp.e(5) $$)), 'organizer cannot stretch check-in after approval');
select is(pg_temp.as_user(21, $$ update events set description_en = 'New text', starts_at = starts_at + interval '1 hour', ends_at = ends_at + interval '1 hour' where id = pg_temp.e(5) $$), '1 rows', 'organizer can still move it and edit the text');
select is(pg_temp.as_user(1, $$ update events set allows_walk_ins = true where id = pg_temp.e(5) $$), '1 rows', 'an admin can');
-- Leaving after running events
update events set created_by = pg_temp.u(21) where id = pg_temp.e(5);
update events set status = 'completed' where id = pg_temp.e(5);
select is(pg_temp.as_user(21, $$ select delete_account() $$), '', 'an organizer with a finished event can delete their account');
select is((select created_by from events where id = pg_temp.e(5)), null, 'the event stays, without their name');
select * from finish();
rollback;
