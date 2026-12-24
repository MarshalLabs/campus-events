begin;
\ir helpers.psql
select plan(39);
-- People: 1 super, 2 IT admin, 3 Arts admin, 11-13 students, 21 IT president, 22 IT deputy, 31 Arts president.

-- Sign-up addresses
select is(private.email_kind('900000099@students.asu.edu.jo'), 'student', 'student address accepted');
select is(private.email_kind('IT.ADMIN@staff.example'), 'staff', 'listed staff accepted, any letter case');
select is(private.email_kind('someone@gmail.com'), null, 'other domain refused');
select is(private.email_kind('1@asu.edu.jo'), null, 'parent domain refused');
select is(private.email_kind('1@students.asu.edu.jo.evil.com'), null, 'look-alike domain refused');
select is(private.email_kind('1@xstudents.asu.edu.jo'), null, 'prefixed domain refused');
select is(private.email_kind('ahmad@students.asu.edu.jo'), null, 'letters before @ refused');
select is(private.email_kind('1+2@students.asu.edu.jo'), null, 'plus address refused');
select is(private.email_kind('1@evil.com@students.asu.edu.jo'), null, 'two @ signs refused');
select is(private.email_kind(''), null, 'empty address refused');
select throws_ok($$ insert into auth.users (id, email) values (gen_random_uuid(), 'x@gmail.com') $$, 'email_not_allowed', 'the table itself refuses a bad address');
select throws_ok($$ update auth.users set email = '900000055@students.asu.edu.jo' where id = pg_temp.u(11) $$, 'email_change_not_allowed', 'an account cannot change its email');
insert into auth.users (id, email, encrypted_password) values (pg_temp.u(98), '900000098@students.asu.edu.jo', 'planted');
select is((select encrypted_password from auth.users where id = pg_temp.u(98)), '', 'a planted password is dropped');
select is((select student_number from profiles where id = pg_temp.u(98)), '900000098', 'number is set from the email');

-- Profile
select ok(pg_temp.denied(pg_temp.as_user(11, $$ update profiles set student_number = '1' where id = auth.uid() $$)), 'student cannot change their number');
select is(pg_temp.as_user(11, $$ update profiles set full_name = 'اسم جديد' where id = auth.uid() $$), '1 rows', 'student can change their name');
select is(pg_temp.as_user(11, $$ select count(*) from profiles $$), '1', 'student sees only their own profile');

-- Roles
select ok(pg_temp.denied(pg_temp.as_user(11, $$ insert into user_roles (user_id, role) values (auth.uid(), 'super_admin') $$)), 'nobody can make themselves admin');
select ok(pg_temp.denied(pg_temp.as_user(11, $$ insert into club_members (club_id, user_id, role) values ('c0000000-0000-4000-8000-000000000003', auth.uid(), 'president') $$)), 'nobody can make themselves president');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ select set_club_leader('c0000000-0000-4000-8000-000000000001', 'deputy', '900000001') $$)), 'a president cannot assign a deputy');
select ok(pg_temp.denied(pg_temp.as_user(2, $$ select grant_faculty_admin('arts.admin@staff.example', 'f0000000-0000-4000-8000-000000000006') $$)), 'a faculty admin cannot create an admin');
select ok(pg_temp.denied(pg_temp.as_user(2, $$ insert into staff_allowlist (email) values ('new@staff.example') $$)), 'a faculty admin cannot add staff');
select ok(pg_temp.denied(pg_temp.as_user(2, $$ insert into faculties (name_ar, name_en) values ('x', 'x') $$)), 'a faculty admin cannot add a faculty');
select is(pg_temp.as_user(2, $$ update clubs set faculty_id = 'f0000000-0000-4000-8000-000000000005' where id = 'c0000000-0000-4000-8000-000000000001' $$), 'ERR: only_super_admin_moves_clubs', 'a faculty admin cannot move a club');
select is(pg_temp.as_user(1, $$ select grant_faculty_admin('arts.admin@staff.example', 'f0000000-0000-4000-8000-000000000007') $$), '', 'the super admin can add an admin');

-- Clubs
select is(pg_temp.as_user(21, $$ update clubs set description = 'جديد' where id = 'c0000000-0000-4000-8000-000000000001' $$), '1 rows', 'president edits own club description');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update clubs set name_en = 'Hacked' where id = 'c0000000-0000-4000-8000-000000000001' $$)), 'president cannot rename the club');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update clubs set description = 'x' where id = 'c0000000-0000-4000-8000-000000000002' $$)), 'president cannot edit another club');
select ok(pg_temp.denied(pg_temp.as_user(2, $$ insert into clubs (faculty_id, name_ar, name_en) values ('f0000000-0000-4000-8000-000000000005', 'x', 'x') $$)), 'IT admin cannot create an Arts club');
select ok(pg_temp.denied(pg_temp.as_user(2, $$ insert into clubs (name_ar, name_en) values ('x', 'x') $$)), 'faculty admin cannot create a club without a faculty');
select is(pg_temp.as_user(2, $$ insert into clubs (faculty_id, name_ar, name_en) values ('f0000000-0000-4000-8000-000000000006', 'نادٍ', 'Club') $$), '1 rows', 'IT admin creates an IT club');

-- Replacing a leader
select is(pg_temp.as_user(2, $$ select set_club_leader('c0000000-0000-4000-8000-000000000001', 'president', '900000001') $$), '', 'IT admin replaces the president');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ update events set title_en = 'mine' where id = pg_temp.e(5) $$)) , 'the old president can no longer edit events');
select ok(pg_temp.denied(pg_temp.as_user(21, $$ select count(*) from event_roster(pg_temp.e(2)) $$)), 'the old president can no longer read registrations');
select is(pg_temp.as_user(11, $$ select is_club_organizer('c0000000-0000-4000-8000-000000000001') $$), 'true', 'the new president has access');

-- Staff removal and account deletion
select is(pg_temp.as_user(1, $$ select remove_staff('arts.admin@staff.example') $$), '', 'super admin removes a staff member');
select ok((select banned_until > now() from auth.users where id = pg_temp.u(3)) and not exists (select 1 from user_roles where user_id = pg_temp.u(3)), 'removed staff lose roles and sign-in');
select is(pg_temp.as_user(11, $$ select delete_account() $$), '', 'a student deletes their account');
select is((select count(*)::int from profiles where id = pg_temp.u(11)) + (select count(*)::int from points_ledger where user_id = pg_temp.u(11)), 0, 'profile and points are gone');
select * from finish();
rollback;
