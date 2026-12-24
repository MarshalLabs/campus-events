@Tags(['backend'])
library;

import 'dart:convert';

import 'package:campus_events/core/cache/json_cache.dart';
import 'package:campus_events/features/absence/data/supabase_absence.dart';
import 'package:campus_events/features/absence/domain/absence.dart';
import 'package:campus_events/features/admin/data/supabase_admin.dart';
import 'package:campus_events/features/auth/data/supabase_auth.dart';
import 'package:campus_events/features/campus_map/data/places_data.dart';
import 'package:campus_events/features/campus_map/domain/route.dart';
import 'package:campus_events/features/channels/data/supabase_channel.dart';
import 'package:campus_events/features/channels/domain/channel.dart';
import 'package:campus_events/features/check_in/data/supabase_check_in.dart';
import 'package:campus_events/features/events/data/supabase_events.dart';
import 'package:campus_events/features/events/domain/event.dart';
import 'package:campus_events/features/external_events/data/supabase_external.dart';
import 'package:campus_events/features/external_events/domain/external_event.dart';
import 'package:campus_events/features/notifications/data/supabase_notifications.dart';
import 'package:campus_events/features/notifications/domain/notifications.dart';
import 'package:campus_events/features/organizer/data/supabase_organizer.dart';
import 'package:campus_events/features/organizer/domain/organizer.dart';
import 'package:campus_events/features/points/data/supabase_points.dart';
import 'package:campus_events/features/points/domain/points.dart';
import 'package:campus_events/features/registration/data/supabase_registration.dart';
import 'package:campus_events/features/registration/domain/registration.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'support.dart';

/// The app's own repositories against the local server.
void main() {
  late JsonCache cache;
  setUpAll(() async => cache = JsonCache(await prefs(), () => 'test'));

  test('student: register, check in, activity saved, marked as submitted', () async {
    final s = await TestStudent.create();
    final president = await signIn('900000021@students.asu.edu.jo');
    final eventId = await createEvent(extra: ', capacity, excuses_absence', values: ', 10, true');
    addTearDown(() async {
      await s.delete();
      await removeEvent(eventId);
      await president.dispose();
    });
    final events = SupabaseEvents(s.db, cache), regs = SupabaseRegistrations(s.db, cache), points = SupabasePoints(s.db, cache);

    final profile = await SupabaseAuth(s.db, cache).profile();
    expect(profile.studentNumber, s.number);
    expect(profile.isComplete, isTrue);

    expect((await events.upcoming()).map((e) => e.id), contains(eventId));
    expect((await events.search(const EventFilter(query: 'اختبار', type: EventType.workshop))).map((e) => e.id), contains(eventId));

    expect(await regs.register(eventId), RegistrationStatus.registered);
    final e = await events.byId(eventId);
    expect(e.seatsLeft, 9);
    expect(e.club.nameEn, 'Software Engineering Club');
    expect(e.point, isNotNull);

    // Absence details, saved from the form
    final absence = SupabaseAbsence(s.db, cache);
    await absence.save(eventId, const AbsenceForm(courseName: 'شبكات', courseNumber: '101', doctorName: 'د. تجريبي'));
    final form = (await absence.forEvent(eventId)).single;
    await absence.setSubmitted(form.id!, true);
    expect((await absence.forEvent(eventId)).single.isSubmitted, isTrue);

    final token = await SupabaseCheckIn(president).token(eventId);
    final live = SupabaseCheckIn(president).watchCount(eventId);
    final counts = <int>[];
    final sub = live.listen(counts.add);
    await until(() => counts.length >= 2); // first load, then connected
    final result = await SupabaseCheckIn(s.db).scan(token.value);
    expect(result.points, 5);
    await expectLater(() => SupabaseCheckIn(s.db).scan(token.value), throwsA(predicate((e) => '$e'.contains('alreadyCheckedIn'))));
    await until(() => counts.last == 1);
    expect(counts.last, 1, reason: 'the organizer count updates live');
    await sub.cancel();

    var a = (await points.activities()).single;
    expect((a.points, a.submission), (5, SubmissionStatus.notSubmitted));
    await PaperSubmitter(s.db).submit(a.attendanceId);
    a = (await points.activities()).single;
    expect(a.submission, SubmissionStatus.submitted);
    await PaperSubmitter(s.db).undo(a.attendanceId);

    final mine = await regs.mine();
    expect((mine.single.attended, mine.single.status), (true, RegistrationStatus.registered));

    final roster = await SupabaseOrganizer(president).roster(eventId);
    expect(roster.single.studentNumber, s.number);
    expect(roster.single.checkedInAt, isNotNull);
  });

  test('club event: create, submit, approve, publish; channel and live inbox', () async {
    final s = await TestStudent.create();
    final president = await signIn('900000022@students.asu.edu.jo');
    final admin = await signIn('it.admin@staff.example');
    final org = SupabaseOrganizer(president), adm = SupabaseAdmin(admin);
    final start = DateTime.now().add(const Duration(days: 3));
    EventDraft draft(DateTime at, {double lat = 32.0391}) => EventDraft(clubId: 'c0000000-0000-4000-8000-000000000001', titleAr: 'من الواجهة', titleEn: 'From the app', descriptionAr: '', descriptionEn: '',
        type: EventType.lecture, startsAt: at, endsAt: at.add(const Duration(hours: 2)), placeId: '10000000-0000-4000-8000-000000000001', boothName: 'ركن 1', boothLat: lat, boothLng: 35.901, capacity: 5);
    final id = await org.saveEvent(draft(start));
    addTearDown(() async {
      await s.delete();
      await removeEvent(id);
      await president.dispose();
      await admin.dispose();
    });
    await org.submit(id);
    expect((await adm.waiting()).map((e) => e.id), contains(id));
    await adm.approve(id, points: 7, excusesAbsence: true);

    await SupabaseRegistrations(s.db, cache).register(id);
    final inbox = SupabaseNotifications(s.db, cache);
    final arrived = <AppNotification>[];
    final sub = inbox.arrivals().listen(arrived.add);
    final posts = <List<ChannelPost>>[];
    final sub2 = SupabaseChannel(s.db, cache).watch(id).listen(posts.add);
    await until(() => posts.length >= 2);
    await Future<void>.delayed(const Duration(seconds: 1)); // arrivals() has no "connected" signal

    final channel = SupabaseChannel(president, cache);
    await channel.post(id, NewPost(kind: PostKind.alert, body: 'تنبيه من النادي', fileName: 'ملف.pdf', fileBytes: Uint8List.fromList('%PDF-1.4'.codeUnits), mimeType: 'application/pdf'));
    await org.saveEvent(draft(start.add(const Duration(hours: 1))), id: id);
    await until(() => arrived.length >= 2 && posts.last.length == 2);
    expect(arrived.map((n) => n.type), containsAll(['channel_alert', 'event_changed']));
    expect(posts.last.length, 2);
    expect(posts.last.map((p) => p.systemKind), contains('time_changed'));
    final withFile = posts.last.firstWhere((p) => p.attachment != null);
    expect((await SupabaseChannel(s.db, cache).attachmentLink(withFile.attachment!)).path, contains(id));
    expect(await SupabaseChannel(s.db, cache).unread(), {id: 2});
    await SupabaseChannel(s.db, cache).markRead(id);
    expect(await SupabaseChannel(s.db, cache).unread(), isEmpty);
    await SupabaseChannel(s.db, cache).setMuted(id, true);
    expect(await SupabaseChannel(s.db, cache).isMuted(id), isTrue);
    await sub.cancel();
    await sub2.cancel();

    // Someone who has not joined cannot fetch the file.
    final other = await TestStudent.create();
    await expectLater(SupabaseChannel(other.db, cache).attachmentLink(withFile.attachment!), throwsA(anything));
    await other.delete();
  });

  test('outside events, places and settings', () async {
    final s = await TestStudent.create();
    addTearDown(s.delete);
    final ext = SupabaseExternal(s.db, cache);
    final list = await ext.search(const ExternalFilter());
    expect(list, isNotEmpty);
    expect(list.every((e) => e.status == ExternalStatus.published), isTrue);
    expect((await ext.search(const ExternalFilter(free: true))).every((e) => e.isFree), isTrue);
    await ext.setSaved(list.first.id, true);
    expect((await ext.saved()).single.id, list.first.id);
    await ext.setSaved(list.first.id, false);
    expect(await ext.saved(), isEmpty);
    final places = await SupabasePlaces(s.db, cache).places();
    expect(places.firstWhere((p) => p.type == 'hall').parent?.nameEn, 'Library');
    final n = SupabaseNotifications(s.db, cache);
    await n.saveSettings(const NotificationSettings(reminders: false));
    expect((await n.settings()).reminders, isFalse);
  });

  test('super admin lists', () async {
    final db = await signIn('super.admin@staff.example');
    addTearDown(db.dispose);
    final adm = SupabaseAdmin(db);
    expect((await adm.admins()).length, greaterThanOrEqualTo(2));
    expect(await adm.staff(), contains('it.admin@staff.example'));
    expect((await adm.leaders('c0000000-0000-4000-8000-000000000001')).map((l) => l.role), ['president', 'deputy']);
    expect((await SupabaseAuth(db, cache).profile()).isSuperAdmin, isTrue);
  });

  test('directions: steps come back in order, students cannot change them', () async {
    final s = await TestStudent.create();
    addTearDown(s.delete);
    const hall = '10000000-0000-4000-8000-000000000011';
    final routes = await SupabasePlaces(s.db, cache).routes(hall);
    final steps = routes.from(StartPoint.gate);
    expect(steps, isNotEmpty);
    expect(steps.map((x) => x.position), List.generate(steps.length, (i) => i + 1));
    final before = await sql('select md5(string_agg(r::text, \',\' order by id)) from route_steps r');
    await s.db.from('route_steps').update({'title_ar': 'x'}).eq('location_id', hall);
    await s.db.from('route_steps').delete().eq('location_id', hall);
    await expectLater(s.db.from('route_steps').insert({'location_id': hall, 'start_point': 'gate', 'position': 50, 'title_ar': 'x', 'title_en': 'x'}), throwsA(isA<PostgrestException>()));
    expect(await sql('select md5(string_agg(r::text, \',\' order by id)) from route_steps r'), before);
  });

  test('cover picture: the club can upload one, a student cannot', () async {
    final s = await TestStudent.create(), president = await signIn('900000021@students.asu.edu.jo');
    addTearDown(() async {
      await s.delete();
      await president.dispose();
    });
    const club = 'c0000000-0000-4000-8000-000000000001';
    // The smallest valid PNG.
    final png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');
    final link = await SupabaseOrganizer(president).uploadImage(club, png, 'image/png', name: 'cover');
    expect((await http.get(Uri.parse(link))).bodyBytes, png);
    await expectLater(SupabaseOrganizer(s.db).uploadImage(club, png, 'image/png', name: 'cover'), throwsA(anything));
  });
}
