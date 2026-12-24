-- Reference data. Safe for a real project: no people and no fake events.
-- Sources and dates: docs/UNIVERSITY.md
insert into public.faculties (id, name_ar, name_en) values
  ('f0000000-0000-4000-8000-000000000001', 'كلية الآداب والعلوم الإنسانية', 'Faculty of Arts and Humanities'),
  ('f0000000-0000-4000-8000-000000000002', 'كلية الحقوق', 'Faculty of Law'),
  ('f0000000-0000-4000-8000-000000000003', 'كلية الأعمال', 'Faculty of Business'),
  ('f0000000-0000-4000-8000-000000000004', 'كلية الصيدلة', 'Faculty of Pharmacy'),
  ('f0000000-0000-4000-8000-000000000005', 'كلية الفنون والتصميم', 'Faculty of Arts and Design'),
  ('f0000000-0000-4000-8000-000000000006', 'كلية تكنولوجيا المعلومات', 'Faculty of Information Technology'),
  ('f0000000-0000-4000-8000-000000000007', 'كلية الهندسة والتكنولوجيا', 'Faculty of Engineering and Technology'),
  ('f0000000-0000-4000-8000-000000000008', 'كلية التمريض', 'Faculty of Nursing'),
  ('f0000000-0000-4000-8000-000000000009', 'كلية الشريعة والدراسات الإسلامية', 'Faculty of Sharia and Islamic Studies'),
  ('f0000000-0000-4000-8000-000000000010', 'كلية العلوم الطبية المساندة', 'Faculty of Allied Medical Sciences'),
  ('f0000000-0000-4000-8000-000000000011', 'كلية العلوم', 'Faculty of Science'),
  ('f0000000-0000-4000-8000-000000000012', 'كلية طب الأسنان', 'Faculty of Dentistry'),
  ('f0000000-0000-4000-8000-000000000013', 'الكلية التقنية', 'Technical College');

-- Building centres from OpenStreetMap (ODbL). UNVERIFIED: the entrance, the
-- written steps and the photo must be checked on campus. Then set is_verified.
insert into public.locations (id, name_ar, name_en, type, lat, lng) values
  ('10000000-0000-4000-8000-000000000001', 'المكتبة', 'Library', 'building', 32.0384294, 35.9008549),
  ('10000000-0000-4000-8000-000000000002', 'الصالة الرياضية', 'Sports hall', 'building', 32.0393890, 35.9010817),
  ('10000000-0000-4000-8000-000000000003', 'كلية طب الأسنان', 'Faculty of Dentistry', 'building', 32.0391556, 35.9022365),
  ('10000000-0000-4000-8000-000000000004', 'كلية العلوم الطبية المساندة', 'Faculty of Allied Medical Sciences', 'building', 32.0381439, 35.9020414);
