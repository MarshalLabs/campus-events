-- FAKE data for development and tests. Never load this into a real project.
-- Every person, event, hall and outside listing here is made up.
create function pg_temp.person(n int, p_email text, p_name text, p_faculty int, p_locale text default 'ar') returns void language plpgsql as $$
declare u uuid := ('a0000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid;
begin
  insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change_token_new, email_change, email_change_token_current, phone_change, phone_change_token, reauthentication_token)
  values ('00000000-0000-0000-0000-000000000000', u, 'authenticated', 'authenticated', p_email, '', now(), '{"provider":"email","providers":["email"]}', '{}', now(), now(), '', '', '', '', '', '', '', '');
  insert into auth.identities (id, user_id, provider_id, provider, identity_data, last_sign_in_at, created_at, updated_at)
  values (gen_random_uuid(), u, u::text, 'email', jsonb_build_object('sub', u::text, 'email', p_email, 'email_verified', true), now(), now(), now());
  update public.profiles set full_name = p_name, locale = p_locale,
    faculty_id = case when p_faculty is not null then ('f0000000-0000-4000-8000-' || lpad(p_faculty::text, 12, '0'))::uuid end where id = u;
end $$;

insert into public.staff_allowlist (email) values ('super.admin@staff.example'), ('it.admin@staff.example'), ('arts.admin@staff.example');

select pg_temp.person(1, 'super.admin@staff.example', 'مشرف عام تجريبي', null);
select pg_temp.person(2, 'it.admin@staff.example', 'مشرف تكنولوجيا المعلومات (تجريبي)', 6);
select pg_temp.person(3, 'arts.admin@staff.example', 'مشرف الفنون والتصميم (تجريبي)', 5);
select pg_temp.person(11, '900000001@students.asu.edu.jo', 'طالب تجريبي أول', 6);
select pg_temp.person(12, '900000002@students.asu.edu.jo', 'طالبة تجريبية ثانية', 6);
select pg_temp.person(13, '900000003@students.asu.edu.jo', 'Third Test Student', 7, 'en');
select pg_temp.person(21, '900000021@students.asu.edu.jo', 'رئيس نادي هندسة البرمجيات (تجريبي)', 6);
select pg_temp.person(22, '900000022@students.asu.edu.jo', 'نائب نادي هندسة البرمجيات (تجريبي)', 6);
select pg_temp.person(31, '900000031@students.asu.edu.jo', 'رئيس نادي الفنون (تجريبي)', 5);

insert into public.user_roles (user_id, role, faculty_id) values
  ('a0000000-0000-4000-8000-000000000001', 'super_admin', null),
  ('a0000000-0000-4000-8000-000000000002', 'faculty_admin', 'f0000000-0000-4000-8000-000000000006'),
  ('a0000000-0000-4000-8000-000000000003', 'faculty_admin', 'f0000000-0000-4000-8000-000000000005');

-- The Software Engineering and Environmental clubs exist at ASU. Their faculty here is a guess for testing, except that the founder confirmed Software Engineering belongs to IT.
insert into public.clubs (id, faculty_id, name_ar, name_en, description, contact) values
  ('c0000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000006', 'نادي هندسة البرمجيات', 'Software Engineering Club', 'وصف تجريبي للنادي.', 'club@example.com'),
  ('c0000000-0000-4000-8000-000000000002', 'f0000000-0000-4000-8000-000000000005', 'نادي الفنون التجريبي', 'Test Arts Club', 'نادٍ غير حقيقي للاختبار.', 'arts@example.com'),
  ('c0000000-0000-4000-8000-000000000003', null, 'نادي البيئة', 'Environmental Club', 'وصف تجريبي للنادي.', 'green@example.com');
insert into public.club_members (club_id, user_id, role) values
  ('c0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000021', 'president'),
  ('c0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000022', 'deputy'),
  ('c0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000031', 'president');

insert into public.locations (id, parent_id, name_ar, name_en, type, floor, lat, lng, directions_ar, directions_en) values
  ('10000000-0000-4000-8000-000000000011', '10000000-0000-4000-8000-000000000001', 'قاعة تجريبية أ', 'Sample hall A', 'hall', '1', 32.0384294, 35.9008549,
   E'ادخل من الباب الرئيسي للمبنى.\nاصعد إلى الطابق الأول.\nالقاعة أول باب على اليمين. (خطوات تجريبية غير مؤكدة)',
   E'Use the main door of the building.\nGo up to the first floor.\nThe hall is the first door on the right. (Sample steps, not verified)');

-- SAMPLE routes to the sample hall, to show the feature. Nobody has walked them, so they stay
-- unverified and the app says so. Real ones: docs/founder/CAMPUS_CHECKLIST.md
insert into public.route_steps (location_id, start_point, is_step_free, position, picture, minutes, title_ar, title_en, text_ar, text_en, landmark_ar, landmark_en)
select '10000000-0000-4000-8000-000000000011'::uuid, v.* from (values
  ('gate', false, 1, 'gate', 0, 'ابدأ من البوابة الرئيسية', 'Start at the main gate', 'ادخل واجعل غرفة الحرس على يمينك', 'Go in and keep the guard room on your right', 'سترى ممراً بين الأشجار', 'You will see a path between trees'),
  ('gate', false, 2, 'path', 2, 'امشِ في الممر المشجّر', 'Walk along the tree path', 'تابع إلى الأمام حتى نهايته، نحو دقيقتين', 'Go straight to its end, about 2 minutes', 'سترى مبنى المكتبة أمامك', 'You will see the Library in front of you'),
  ('gate', false, 3, 'building', 1, 'ادخل المكتبة', 'Enter the Library', 'من الباب الزجاجي الكبير أمامك', 'By the large glass door in front of you', 'سترى الدرج أمامك والمصعد على يسارك', 'You will see stairs ahead and a lift on your left'),
  ('gate', false, 4, 'stairs', 1, 'اصعد إلى الطابق الأول', 'Go up to the first floor', 'الدرج أمامك، طابق واحد', 'The stairs are in front of you, one floor', 'سترى رقم الطابق على الجدار', 'You will see the floor number on the wall'),
  ('gate', false, 5, 'door', 1, 'وصلت إلى القاعة', 'You are at the hall', 'أول باب على يمينك', 'The first door on your right', 'اسم القاعة مكتوب بجانب الباب', 'The name of the hall is beside the door'),
  ('gate', true, 1, 'gate', 0, 'ابدأ من البوابة الرئيسية', 'Start at the main gate', 'ادخل من الممر المستوي على اليمين', 'Use the level path on the right', 'سترى ممراً بين الأشجار', 'You will see a path between trees'),
  ('gate', true, 2, 'path', 3, 'امشِ في الممر المشجّر', 'Walk along the tree path', 'الممر مستوٍ حتى نهايته، نحو 3 دقائق', 'The path is level to its end, about 3 minutes', 'سترى مبنى المكتبة أمامك', 'You will see the Library in front of you'),
  ('gate', true, 3, 'building', 1, 'ادخل المكتبة', 'Enter the Library', 'من الباب الزجاجي الكبير، والمصعد على يسارك', 'By the large glass door. The lift is on your left', 'سترى باب المصعد', 'You will see the lift door'),
  ('gate', true, 4, 'door', 1, 'وصلت إلى القاعة', 'You are at the hall', 'اخرج من المصعد في الطابق الأول، القاعة أول باب على يمينك', 'Leave the lift on the first floor. The hall is the first door on your right', 'اسم القاعة مكتوب بجانب الباب', 'The name of the hall is beside the door'),
  ('parking', false, 1, 'path', 1, 'اخرج من موقف السيارات', 'Leave the car park', 'من جهة المكتبة، نحو دقيقة', 'On the Library side, about 1 minute', 'سترى مبنى المكتبة أمامك', 'You will see the Library in front of you'),
  ('parking', false, 2, 'building', 1, 'ادخل المكتبة', 'Enter the Library', 'من الباب الزجاجي الكبير أمامك', 'By the large glass door in front of you', 'سترى الدرج أمامك', 'You will see stairs ahead'),
  ('parking', false, 3, 'door', 1, 'وصلت إلى القاعة', 'You are at the hall', 'اصعد طابقاً واحداً، القاعة أول باب على يمينك', 'Go up one floor. The hall is the first door on your right', 'اسم القاعة مكتوب بجانب الباب', 'The name of the hall is beside the door')
) v;

create function pg_temp.ev(n int, club int, fac int, t_ar text, t_en text, typ text, st text, starts interval, len interval, cap int, pts int,
  loc text default '10000000-0000-4000-8000-000000000011', excuses boolean default false, url text default null, walk boolean default false) returns void language sql as $$
  insert into public.events (id, club_id, faculty_id, location_id, title_ar, title_en, description_ar, description_en, type, status, starts_at, ends_at,
    capacity, points, excuses_absence, registration_url, allows_walk_ins, published_at)
  values (('e0000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid, ('c0000000-0000-4000-8000-' || lpad(club::text, 12, '0'))::uuid,
    ('f0000000-0000-4000-8000-' || lpad(fac::text, 12, '0'))::uuid, loc::uuid, t_ar, t_en,
    'فعالية تجريبية لعرض التطبيق. الوصف الحقيقي يكتبه النادي.', 'A sample event for the demo. The club writes the real description.', typ, st,
    date_trunc('minute', now()) + starts, date_trunc('minute', now()) + starts + len, cap, pts, excuses, url, walk,
    case when st in ('published', 'completed') then now() - interval '7 days' end)
$$;
select pg_temp.ev(1, 1, 6, 'ورشة أساسيات Git', 'Git basics workshop', 'workshop', 'published', '-20 minutes', '2 hours', 40, 5, walk => true);
select pg_temp.ev(2, 1, 6, 'مسابقة البرمجة', 'Programming contest', 'competition', 'published', '1 day 3 hours', '4 hours', 2, 10, excuses => true);
select pg_temp.ev(3, 2, 5, 'معرض تصميم الملصقات', 'Poster design exhibition', 'exhibition', 'published', '2 days', '5 hours', null, 3, '10000000-0000-4000-8000-000000000003');
select pg_temp.ev(4, 3, 11, 'حملة زراعة الأشجار', 'Tree planting day', 'volunteering', 'published', '4 days', '3 hours', 60, 8, '10000000-0000-4000-8000-000000000002', url => 'https://forms.example.com/tree-day');
select pg_temp.ev(5, 1, 6, 'ورشة اختبار البرمجيات', 'Software testing workshop', 'workshop', 'pending', '6 days', '2 hours', 25, null);
select pg_temp.ev(6, 2, 5, 'أساسيات الخط العربي', 'Arabic calligraphy basics', 'workshop', 'draft', '9 days', '2 hours', 20, null);
select pg_temp.ev(7, 1, 6, 'محاضرة عن المصادر المفتوحة', 'Open source talk', 'lecture', 'completed', '-6 days', '2 hours', 50, 4);
insert into public.event_booths (event_id, name, lat, lng, description) values
  ('e0000000-0000-4000-8000-000000000003', 'ركن المعرض', 32.0394100, 35.9017500, 'ركن مؤقت تجريبي.');

insert into public.registrations (event_id, user_id, source, status) values
  ('e0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000012', 'app', 'registered'),
  ('e0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000012', 'app', 'registered'),
  ('e0000000-0000-4000-8000-000000000007', 'a0000000-0000-4000-8000-000000000011', 'app', 'registered');
insert into public.attendance (id, event_id, user_id, method, checked_in_at) values
  ('d0000000-0000-4000-8000-000000000001', 'e0000000-0000-4000-8000-000000000007', 'a0000000-0000-4000-8000-000000000011', 'qr', now() - interval '6 days');
insert into public.points_ledger (user_id, attendance_id, kind, amount) values
  ('a0000000-0000-4000-8000-000000000011', 'd0000000-0000-4000-8000-000000000001', 'award', 4);
insert into public.channel_posts (event_id, author_id, kind, body, is_pinned, created_at) values
  ('e0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000021', 'message', 'أحضروا الحاسوب المحمول والشاحن.', true, now() - interval '2 hours');

insert into public.external_events (id, title_ar, title_en, description_ar, description_en, type, field, organizer_name, starts_at, ends_at, registration_deadline,
  is_online, city, place, lat, lng, fee, eligibility, team_size, official_url, status, suggested_by_club_id) values
  ('b0000000-0000-4000-8000-000000000001', 'هاكاثون تجريبي للحلول الذكية', 'Sample smart solutions hackathon', 'فعالية غير حقيقية لعرض التطبيق.', 'A made-up listing for the demo.', 'hackathon', 'technology', 'جهة تجريبية', now() + interval '12 days', now() + interval '14 days', now() + interval '5 days', false, 'عمّان', 'مكان تجريبي', 31.9539, 35.9106, 0, 'طلبة الجامعات', '3-5', 'https://hackathon.example.com/register', 'published', null),
  ('b0000000-0000-4000-8000-000000000002', 'مسابقة تصميم عبر الإنترنت', 'Online design competition', 'فعالية غير حقيقية لعرض التطبيق.', 'A made-up listing for the demo.', 'competition', 'design', 'جهة تجريبية', now() + interval '20 days', now() + interval '21 days', now() + interval '15 days', true, null, null, null, null, 10, 'الجميع', '1', 'https://design.example.com/join', 'published', null),
  ('b0000000-0000-4000-8000-000000000003', 'مؤتمر أمن معلومات تجريبي', 'Sample security conference', 'اقتراح غير حقيقي.', 'A made-up suggestion.', 'conference', 'technology', 'جهة تجريبية', now() + interval '30 days', now() + interval '31 days', now() + interval '25 days', false, 'إربد', 'مكان تجريبي', null, null, 25, null, null, 'https://conference.example.com', 'pending', 'c0000000-0000-4000-8000-000000000001');
-- Seed rows should not appear as unread news.
delete from public.notifications;
