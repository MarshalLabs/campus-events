begin;
\ir helpers.psql
select plan(12);
-- People: 1 super, 2 IT admin, 11 student, 21 president. The sample hall has three routes.
select is(pg_temp.as_user(11, $$ select count(*) from route_steps $$), '12', 'a student reads the steps');
select is(pg_temp.as_user(11, $$ select count(*) from route_steps where is_verified $$), '0', 'sample steps are marked unverified');
set local role anon;
select throws_like($$ select count(*) from public.route_steps $$, '%permission denied%', 'signed out: nothing');
reset role;
select ok(pg_temp.denied(pg_temp.as_user(11, $$ insert into route_steps (location_id, start_point, position, title_ar, title_en) values ('10000000-0000-4000-8000-000000000001', 'gate', 1, 'x', 'x') $$)), 'a student cannot add a step');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update route_steps set title_en = 'Hacked' $$)), 'a president cannot change steps');
select ok(pg_temp.denied(pg_temp.as_user(2, $$ update route_steps set is_verified = true $$)), 'a faculty admin cannot mark steps as checked');
select ok(pg_temp.denied(pg_temp.as_user(2, $$ delete from route_steps $$)), 'a faculty admin cannot delete steps');
select is(pg_temp.as_user(1, $$ insert into route_steps (location_id, start_point, position, title_ar, title_en) values ('10000000-0000-4000-8000-000000000001', 'gate', 1, 'أ', 'A') $$), '1 rows', 'the super admin can add a step');
select is(pg_temp.as_user(1, $$ update route_steps set is_verified = true where start_point = 'parking' $$), '3 rows', 'the super admin can mark steps as checked');
select throws_ok($$ insert into route_steps (location_id, start_point, position, title_ar, title_en) values ('10000000-0000-4000-8000-000000000001', 'gate', 1, 'x', 'x') $$, '23505', null, 'two steps cannot share a position');
select throws_ok($$ insert into route_steps (location_id, start_point, position, title_ar, title_en) values ('10000000-0000-4000-8000-000000000001', 'roof', 2, 'x', 'x') $$, '23514', null, 'an unknown start point is refused');
select throws_ok($$ insert into route_steps (location_id, start_point, position, title_ar, title_en, photo_url) values ('10000000-0000-4000-8000-000000000001', 'gate', 3, 'x', 'x', 'javascript:alert(1)') $$, '23514', null, 'a photo must be a web address');
select * from finish();
rollback;
