begin;
\ir helpers.psql
select plan(40);
create temp table t as select private.make_token(pg_temp.e(1), now() + interval '45 seconds') good, private.make_token(pg_temp.e(1), now() - interval '1 second') old,
  private.make_token(pg_temp.e(2), now() + interval '45 seconds') early;
create function pg_temp.scan(who int, tok text) returns text language sql as $$ select pg_temp.as_user(who, format('select check_in(%L)', tok)) $$;

select ok(pg_temp.as_user(21, $$ select token from issue_check_in_token(pg_temp.e(1)) $$) like pg_temp.e(1) || '.%', 'organizer gets a token');
select ok(pg_temp.denied(pg_temp.as_user(11, $$ select token from issue_check_in_token(pg_temp.e(1)) $$)), 'a student cannot get a token');
select ok(pg_temp.denied(pg_temp.as_user(31, $$ select token from issue_check_in_token(pg_temp.e(1)) $$)), 'another club cannot get a token');
select is(pg_temp.as_user(21, $$ select token from issue_check_in_token(pg_temp.e(2)) $$), 'ERR: check_in_not_open', 'no token before the window opens');
select ok(pg_temp.denied(pg_temp.as_user(11, $$ select value from private.settings where key = 'qr_secret' $$)), 'the signing key cannot be read');
select ok(pg_temp.denied(pg_temp.as_user(11, $$ select private.sign('x') $$)), 'nor can a student sign');

select is(pg_temp.scan(12, (select old from t)), 'ERR: token_expired', 'expired token refused');
select is(pg_temp.scan(12, (select replace(good, pg_temp.e(1)::text, pg_temp.e(3)::text) from t)), 'ERR: token_invalid', 'token moved to another event refused');
select is(pg_temp.scan(12, (select split_part(good, '.', 1) || '.9999999999.' || split_part(good, '.', 3) from t)), 'ERR: token_invalid', 'token with a longer expiry refused');
select is(pg_temp.scan(12, 'hello'), 'ERR: token_invalid', 'random QR refused');
select is(pg_temp.scan(12, (select early from t)), 'ERR: check_in_not_open', 'scan before the window refused');
select ok(pg_temp.scan(12, (select good from t)) like '%"points": 5%', 'registered student checks in');
select is(pg_temp.scan(12, (select good from t)), 'ERR: already_checked_in', 'second scan refused');
select is((select sum(amount)::int from points_ledger where user_id = pg_temp.u(12)), 5, 'points were added once');
select ok(pg_temp.scan(11, (select good from t)) like '%attendance_id%', 'walk-in allowed when the event allows it');
update events set allows_walk_ins = false where id = pg_temp.e(1);
select is(pg_temp.scan(13, (select good from t)), 'ERR: not_registered', 'walk-in refused when it does not');

-- Optional distance check
update events set allows_walk_ins = true, check_in_radius_m = 100 where id = pg_temp.e(1);
select is(pg_temp.scan(13, (select good from t)), 'ERR: location_required', 'location needed when the event asks for it');
select is(pg_temp.as_user(13, format('select check_in(%L, 31.95, 35.91)', (select good from t))), 'ERR: too_far', 'far away refused');
select ok(pg_temp.as_user(13, format('select check_in(%L, 32.0385, 35.9009)', (select good from t))) like '%attendance_id%', 'close by accepted');

-- Direct writes
select ok(pg_temp.denied(pg_temp.as_user(11, $$ insert into attendance (event_id, user_id, method) values (pg_temp.e(3), auth.uid(), 'qr') $$)), 'student cannot write attendance');
select ok(pg_temp.denied(pg_temp.as_user(11, $$ insert into points_ledger (user_id, attendance_id, kind, amount) values (auth.uid(), 'd0000000-0000-4000-8000-000000000001', 'award', 50) $$)), 'student cannot write points');
select is(pg_temp.as_user(11, $$ select count(*) from points_ledger where user_id <> auth.uid() $$), '0', 'student cannot read other points');
select is(pg_temp.as_user(21, $$ select count(*) from points_ledger where user_id <> auth.uid() $$), '0', 'nor can an organizer');
select throws_ok($$ update points_ledger set amount = 100 $$, 'ledger_is_append_only', 'ledger rows cannot change');
select throws_ok($$ delete from points_ledger $$, 'ledger_is_append_only', 'or be deleted');

-- Manual check-in
select is(pg_temp.as_user(21, $$ select manual_check_in(pg_temp.e(1), '900000031', ' ') $$), 'ERR: reason_required', 'manual check-in needs a reason');
select is(pg_temp.as_user(21, $$ select manual_check_in(pg_temp.e(1), '900000021', 'me') $$), 'ERR: cannot_check_in_self', 'organizer cannot check in themselves');
select ok(pg_temp.as_user(21, $$ select manual_check_in(pg_temp.e(1), '900000031', 'الكاميرا معطلة') $$) not like 'ERR%', 'manual check-in works');
select is((select count(*)::int from audit_log where action = 'manual_check_in'), 1, 'and is logged');

-- Reversal
select ok(pg_temp.denied(pg_temp.as_user(3, $$ select reverse_points('d0000000-0000-4000-8000-000000000001', 'x') $$)), 'Arts admin cannot reverse IT points');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ select reverse_points('d0000000-0000-4000-8000-000000000001', 'x') $$)), 'an organizer cannot reverse points');
select is(pg_temp.as_user(2, $$ select reverse_points('d0000000-0000-4000-8000-000000000001', 'سُجّل بالخطأ') $$), '', 'IT admin reverses');
select is(pg_temp.as_user(2, $$ select reverse_points('d0000000-0000-4000-8000-000000000001', 'x') $$), 'ERR: already_reversed', 'only once');

-- Paper status
select is(pg_temp.as_user(11, $$ insert into points_submissions (attendance_id) values ('d0000000-0000-4000-8000-000000000001') $$), '1 rows', 'student marks their activity');
select ok(pg_temp.denied(pg_temp.as_user(12, $$ insert into points_submissions (attendance_id) select id from attendance where false union select 'd0000000-0000-4000-8000-000000000001' $$)) , 'not someone else''s');
select ok(pg_temp.denied(pg_temp.as_user(11, $$ update points_submissions set status = 'confirmed' $$)), 'student cannot confirm');
select is(pg_temp.as_user(11, $$ delete from points_submissions $$), '1 rows', 'student can undo');

-- Absence details
select ok(pg_temp.denied(pg_temp.as_user(11, $$ insert into absence_forms (event_id, course_name, course_number, doctor_name) values (pg_temp.e(1), 'x', '1', 'x') $$)), 'refused without the label');
select is(pg_temp.as_user(12, $$ insert into absence_forms (event_id, course_name, course_number, doctor_name, form_submitted_at) values (pg_temp.e(2), 'شبكات', '101', 'د. تجريبي', now()) $$), '1 rows', 'saved with the label');
select is(concat(pg_temp.as_user(21, 'select count(*) from absence_forms'), pg_temp.as_user(1, 'select count(*) from absence_forms'), pg_temp.as_user(11, 'select count(*) from absence_forms')), '000', 'no organizer, admin or other student can read it');
select * from finish();
rollback;
