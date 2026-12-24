import 'dart:convert';
import 'dart:io';

import 'package:campus_events/core/error/failure.dart';
import 'package:campus_events/core/format/dates.dart';
import 'package:campus_events/core/router/router.dart';
import 'package:campus_events/core/theme/tokens.dart';
import 'package:campus_events/features/auth/domain/auth.dart';
import 'package:campus_events/features/campus_map/domain/place.dart';
import 'package:campus_events/features/campus_map/domain/route.dart';
import 'package:campus_events/features/channels/domain/channel.dart';
import 'package:campus_events/features/events/domain/event.dart';
import 'package:campus_events/features/events/presentation/home_screen.dart' show homeCard;
import 'package:campus_events/features/notifications/domain/notifications.dart';
import 'package:campus_events/features/organizer/domain/organizer.dart';
import 'package:campus_events/features/registration/domain/registration.dart';
import 'package:campus_events/features/workspace/workspace.dart';
import 'package:campus_events/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  group('main button on event details', () {
    EventAction act(Event e, {RegistrationStatus? r, bool attended = false, DateTime? t}) => eventAction(e, registration: r, attended: attended, now: t ?? now);
    const reg = RegistrationStatus.registered;
    test('open event', () => expect(act(event('a', capacity: 5)), EventAction.register));
    test('full event', () => expect(act(event('a', capacity: 5, registered: 5)), EventAction.joinWaitlist));
    test('Google Form event never shows a waitlist', () => expect(act(event('a', capacity: 5, registered: 9, form: 'https://x.example')), EventAction.openForm));
    test('registered, before', () => expect(act(event('a'), r: reg), EventAction.getDirections));
    test('registered, check-in open', () => expect(act(event('a', starts: at(0)), r: reg), EventAction.checkIn));
    test('not registered, check-in open, no walk-ins', () => expect(act(event('a', starts: at(0))), EventAction.register));
    test('walk-in', () => expect(act(event('a', starts: at(0), walkIns: true)), EventAction.checkIn));
    test('waitlisted', () => expect(act(event('a', capacity: 1, registered: 1), r: RegistrationStatus.waitlisted), EventAction.waitlisted));
    test('attended wins over everything', () => expect(act(event('a', status: EventStatus.cancelled), attended: true), EventAction.attended));
    test('ended', () => expect(act(event('a', starts: at(-9))), EventAction.ended));
    test('cancelled', () => expect(act(event('a', status: EventStatus.cancelled), r: reg), EventAction.cancelled));
  });

  test('home groups: midnight in Amman is the line between today and this week', () {
    final midnight = Dates.fromAmman(2026, 12, 25);
    final g = groupForHome([
      event('now', starts: at(-1)), event('late', starts: midnight.subtract(const Duration(minutes: 1))), event('tomorrow', starts: midnight),
      event('lastDay', starts: Dates.fromAmman(2026, 12, 31, 23, 59)), event('later', starts: Dates.fromAmman(2027, 1, 1)), event('ended', starts: at(-9)), event('gone', status: EventStatus.cancelled),
    ], now, Dates.dayStart(now));
    String ids(List<Event> l) => l.map((e) => e.id).join(',');
    expect([ids(g.now), ids(g.today), ids(g.week), ids(g.later)], ['now', 'late', 'tomorrow,lastDay', 'later']);
  });

  test('dates are shown in Amman time, with Jordanian month names', () {
    const ar = Dates('ar'), en = Dates('en');
    expect(ar.fullDate(now), 'الخميس، 24 كانون الأول 2026');
    expect(en.fullDate(now), 'Thursday, 24 December 2026');
    expect([ar.time(now), en.time(now)], ['10:30 ص', '10:30 AM']);
    expect(en.time(DateTime.utc(2026, 1, 1, 21)), '12:00 AM');
    expect(en.numeric(DateTime.utc(2026, 1, 1, 21)), '02/01/2026');
    expect(Dates.amman(Dates.fromAmman(2026, 7, 5, 9, 15)).hour, 9);
  });

  test('university number becomes an email; Arabic digits work', () {
    expect(studentEmail(' ٢٠٢٣١٢٣ ', 'students.asu.edu.jo'), '2023123@students.asu.edu.jo');
    for (final bad in ['', 'ahmad', '1 2', '1@x', '1' * 21]) {
      expect(studentEmail(bad, 'x'), isNull, reason: bad);
    }
  });

  test('CSV opens in Excel: UTF-8 mark, quotes, and no formulas', () {
    final csv = attendanceCsv([const Attendee(userId: '1', name: '=HYPERLINK("x")', studentNumber: '1', status: 'registered'), Attendee(userId: '2', name: 'سارة، "س"', studentNumber: '2', status: 'registered', checkedInAt: now)],
        header: ['الاسم', 'الرقم', 'الوقت'], time: const Dates('en').time);
    expect(csv.codeUnitAt(0), 0xFEFF);
    expect(csv, contains('"\'=HYPERLINK(""x"")"'));
    expect(csv, contains('"سارة، ""س""","2","10:30 AM"'));
  });

  test('outside events: days left and closing', () {
    expect(outside('a', deadline: at(1)).daysLeft(now), 0);
    expect(outside('a', deadline: at(49)).daysLeft(now), 2);
    expect(outside('a', deadline: now).registrationClosed(now), isTrue);
    expect(outside('a').host, 'hackathon.example.org');
  });

  test('automatic posts show the line for the reader\'s language', () {
    final p = ChannelPost(id: '1', eventId: 'e', kind: PostKind.alert, body: 'عربي\nEnglish', createdAt: now, systemKind: 'cancelled');
    expect([p.text('ar'), p.text('en')], ['عربي', 'English']);
  });

  test('walking directions open for every kind of position', () {
    expect(walkingLinks(32.0391, 35.9012).first.toString(), 'https://www.google.com/maps/dir/?api=1&destination=32.0391,35.9012&travelmode=walking');
    expect(event('a', booth: const Booth(name: 'b', lat: 1, lng: 2)).point, (lat: 1.0, lng: 2.0));
  });

  test('redirects', () {
    String? r(String path, {String? user, bool? complete}) => redirectFor(path: path, user: AsyncData(user), complete: AsyncData(complete));
    expect(r('/home'), '/signin');
    expect(r('/privacy'), isNull);
    expect(r('/home', user: 'u', complete: false), '/onboarding');
    expect(r('/signin', user: 'u', complete: true), '/home');
    expect(r('/admin', user: 'u', complete: true), isNull);
    expect(redirectFor(path: '/home', user: const AsyncLoading(), complete: const AsyncLoading()), '/splash');
  });

  test('every notification opens a real screen', () {
    for (final t in ['event', 'channel', 'absence', 'external_event', 'review_event', 'review_external', 'organizer_event']) {
      expect(routeFor(t, 'id'), isNot('/inbox'), reason: t);
    }
    expect(routeFor('something_new', 'id'), '/inbox');
  });

  test('every error the database can raise has its own message', () {
    final sql = Directory('supabase/migrations').listSync().whereType<File>().map((f) => f.readAsStringSync()).join();
    final codes = RegExp(r"raise exception '([a-z_]+)'").allMatches(sql).map((m) => m[1]!).toSet();
    expect(codes, isNotEmpty);
    // These stop attacks on the API. No screen can cause them, so they show the general message.
    const guards = {'ledger_is_append_only', 'wrong_role', 'email_change_not_allowed'};
    expect(codes.where((c) => Failure.fromCode(c) == null).toSet(), guards);
  });

  test('Arabic and English have the same strings, and Arabic has all plural forms', () {
    Map<String, dynamic> read(String l) => jsonDecode(File('lib/l10n/app_$l.arb').readAsStringSync());
    final ar = read('ar')..removeWhere((k, _) => k.startsWith('@')), en = read('en')..removeWhere((k, _) => k.startsWith('@'));
    expect(ar.keys.toSet(), en.keys.toSet());
    final l = lookupL10n(const Locale('ar'));
    expect([1, 2, 3, 11, 100].map(l.pointsCount), ['نقطة واحدة', 'نقطتان', '3 نقاط', '11 نقطة', '100 نقطة']);
  });

  test('points in the app are never called official', () {
    final l = lookupL10n(const Locale('en'));
    expect(l.recordedInApp, 'Recorded in app');
    expect(l.pilotNote, 'Student project, pilot version');
    for (final s in [l.recordedInApp, l.recordedInAppNote, l.points]) {
      expect(s.toLowerCase(), isNot(contains('official')));
    }
  });

  group('contrast (WCAG 2.2 AA)', () {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
    }

    for (final (name, c) in [('light', AppColors.light), ('dark', AppColors.dark)]) {
      test(name, () {
        final pages = [c.background, c.surface, c.soft];
        final text = {
          'text': (c.text, pages), 'muted': (c.muted, pages), 'primary': (c.primary, pages), 'onPrimary': (c.onPrimary, [c.primary]),
          'onTint': (c.onTint, [c.tint]), 'tintMuted': (c.tintMuted, [c.tint]), 'onAccent': (c.onAccent, [c.accent]), 'neutral': (c.neutral, [c.neutralSoft]),
          'onNight': (AppColors.onNight, [c.card, c.cardButton, AppColors.night, AppColors.nightButton]), 'onNightMuted': (AppColors.onNightMuted, [c.card, AppColors.night]),
          'success': (c.success, [c.successSoft, c.surface, c.background]), 'warning': (c.warning, [c.warningSoft, c.surface, c.background]), 'danger': (c.danger, [c.dangerSoft, c.surface, c.background]),
          'white on danger': (c.surface, [c.danger]), 'snackbar': (c.background, [c.text]),
        };
        text.forEach((k, v) {
          for (final bg in v.$2) {
            expect(ratio(v.$1, bg), greaterThanOrEqualTo(4.5), reason: '$k on $bg');
          }
        });
        // Things that are not text: control borders, a switch that is off, and the filled part of an arch.
        expect(ratio(c.muted, c.surface), greaterThanOrEqualTo(3));
        expect(ratio(c.track, c.surface), greaterThanOrEqualTo(3));
        expect(ratio(AppColors.nightAccent, c.card), greaterThanOrEqualTo(3));
      });
    }
  });

  group('one status in a list, the most urgent first', () {
    EventMark? mark(Event e, {RegistrationStatus? r, bool attended = false}) => eventMark(e, registration: r, attended: attended, now: now);
    const reg = RegistrationStatus.registered, wait = RegistrationStatus.waitlisted;
    test('cancelled wins', () => expect(mark(event('a', starts: at(-1), status: EventStatus.cancelled), r: reg, attended: true), EventMark.cancelled));
    test('then happening now', () => expect(mark(event('a', starts: at(-1), ends: at(1)), r: reg, attended: true), EventMark.live));
    test('then checked in', () => expect(mark(event('a', starts: at(-9)), r: reg, attended: true), EventMark.checkedIn));
    test('then waitlisted, before full', () => expect(mark(event('a', capacity: 1, registered: 1), r: wait), EventMark.waitlisted));
    test('registered says so even when full', () => expect(mark(event('a', capacity: 1, registered: 1), r: reg), EventMark.registered));
    test('full', () => expect(mark(event('a', capacity: 1, registered: 1)), EventMark.full));
    test('nothing to say', () => expect(mark(event('a')), isNull));
  });

  test('main card on Home: my open check-in, then my next event, then something happening now', () {
    MyEvent my(Event e, {bool attended = false}) => MyEvent(event: e, status: RegistrationStatus.registered, attended: attended);
    final live = event('live', starts: at(-1), ends: at(1)), walkIn = event('walkIn', starts: at(-1), ends: at(1), walkIns: true), next = event('next', starts: at(5)), later = event('later', starts: at(9));
    expect(homeCard([live], [my(next), my(live)], now)!.event.id, 'live');
    expect(homeCard([live], [my(live)], now)!.canCheckIn, isTrue);
    expect(homeCard([live], [my(later), my(next)], now)!.event.id, 'next');
    expect(homeCard([live], const [], now)!.canCheckIn, isFalse, reason: 'not registered, and no walk-ins');
    expect(homeCard([walkIn], const [], now)!.canCheckIn, isTrue);
    expect(homeCard([walkIn], [my(walkIn, attended: true)], now)!.canCheckIn, isFalse);
    expect(homeCard([next], const [], now), isNull);
  });

  test('two events in one hall at the same time', () {
    final e = event('a', starts: at(3), ends: at(5));
    String ids(List<Event> l) => l.map((e) => e.id).join(',');
    expect(ids(placeClashes(e, [e, event('b', starts: at(4)), event('c', starts: at(5)), event('d', starts: at(1), ends: at(3)), event('gone', starts: at(4), status: EventStatus.cancelled), event('else', starts: at(4), place: library)])), 'b');
    expect(placeClashes(event('x', place: null), [event('b', place: null)]), isEmpty);
  });

  test('walking routes: order, choices, and no invented time', () {
    final r = WalkRoutes([routeStep(2, 'b', 'ب', minutes: 2), routeStep(1, 'a', 'أ', minutes: 1), routeStep(1, 'ramp', 'منحدر', stepFree: true), routeStep(1, 'p', 'م', start: StartPoint.parking)]);
    expect(r.starts, [StartPoint.gate, StartPoint.parking]);
    expect(r.from(StartPoint.gate).map((s) => s.titleEn), ['a', 'b']);
    expect([r.hasStepFree(StartPoint.gate), r.hasStepFree(StartPoint.parking)], [true, false]);
    expect([walkMinutes(r.from(StartPoint.gate)), walkMinutes(r.from(StartPoint.gate, stepFree: true)), walkMinutes(const [])], [3, null, null]);
  });

  test('workspaces follow the roles', () {
    List<String> of(Profile p) => workspacesFor(p).map((w) => w.key).toList();
    expect(of(student), ['student']);
    expect(of(president), ['student', 'club:c1']);
    expect(of(facultyAdmin), ['admin']);
    expect(of(const Profile(id: 'x', fullName: 'x')), ['student']);
  });

  test('domain code uses neither Flutter widgets nor Supabase', () {
    for (final f in Directory('lib/features').listSync(recursive: true).whereType<File>().where((f) => f.path.contains('/domain/'))) {
      expect(f.readAsStringSync(), isNot(matches(RegExp('package:(flutter|material_ui|supabase)'))), reason: f.path);
    }
  });
}
