import 'package:campus_events/core/error/failure.dart';
import 'package:campus_events/features/absence/domain/absence.dart';
import 'package:campus_events/features/auth/domain/auth.dart';
import 'package:campus_events/features/events/domain/event.dart';
import 'package:campus_events/features/external_events/domain/external_event.dart';
import 'package:campus_events/features/registration/domain/registration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app.dart';
import '../support/contrast.dart';
import '../support/fakes.dart';

World _student() => World()
  ..join('today', RegistrationStatus.registered)
  ..attend('now')
  ..forms = [const AbsenceForm(id: 'a', courseName: 'شبكات الحاسوب', courseNumber: '101', doctorName: 'د. تجريبي')];
World _admin() => World(me: superAdmin)
  ..events = [event('wait', status: EventStatus.pending, points: null)]
  ..external = [outside('x1'), outside('s1', status: ExternalStatus.pending, clubId: 'c1')];
World _club() => World(me: president);

/// Every screen, by route.
final screens = <String, (String, World Function())>{
  'signin': ('/signin', () => World(signedIn: false)), 'code': ('/code', () => World(signedIn: false)),
  'onboarding': ('/onboarding', () => World(me: const Profile(id: 'n', studentNumber: '900000009'))),
  'edit-details': ('/edit-details', _student), 'home': ('/home', _student), 'search': ('/search', _student), 'map': ('/map', _student), 'my-events': ('/my', _student), 'settings': ('/settings', _student), 'directions': ('/event/today/directions', _student), 'walk': ('/event/today/directions/walk?from=gate', _student), 'directions-place': ('/place/p1/directions', World.new),
  'event': ('/event/today', _student), 'event-new': ('/event/full', World.new), 'event-map': ('/event/today/map', _student), 'channel': ('/event/today/channel', _student), 'absence': ('/event/today/absence', _student),
  'external': ('/external/x1', World.new), 'external-closed': ('/external/x2', World.new), 'scan': ('/scan', _student), 'activities': ('/activities', _student), 'activity': ('/activity/act-now', _student), 'inbox': ('/inbox', _student),
  'notification-settings': ('/notification-settings', _student), 'about': ('/about', _student), 'privacy': ('/privacy', _student),
  'settings-club': ('/settings', _club), 'club': ('/club', _club), 'club-events': ('/club/events', _club), 'club-about': ('/club/about', _club), 'inbox-page': ('/notifications', _club), 'event-form': ('/organizer/new?club=c1', _club), 'event-edit': ('/organizer/event/today/edit', _club), 'manage': ('/organizer/event/today', _club),
  'live-check-in': ('/organizer/event/today/check-in', _club), 'roster': ('/organizer/event/today/roster', _club), 'channel-organizer': ('/event/today/channel', _club), 'suggest': ('/external-form?club=c1', _club),
  'admin': ('/admin', _admin), 'admin-events': ('/admin/events', _admin), 'admin-club-events': ('/organizer/club/c1', _admin), 'admin-event': ('/admin/event/wait', _admin), 'admin-external': ('/admin/external/s1', _admin), 'admin-report': ('/admin/external/x1', _admin), 'admin-clubs': ('/admin/clubs', _admin), 'admin-people': ('/admin/people', _admin), 'external-form': ('/external-form', _admin),
};

void main() {
  for (final MapEntry(key: name, value: (route, world)) in screens.entries) {
    for (final (lang, scale, light) in const [('ar', 1.0, true), ('en', 1.0, false), ('ar', 2.0, false), ('en', 2.0, true)]) {
      final mode = '$name $lang ${scale}x ${light ? 'light' : 'dark'}', brightness = light ? Brightness.light : Brightness.dark;
      testWidgets('$mode: fits a phone, readable', (t) async {
        final a = await startApp(t, world: world(), lang: lang, textScale: scale, brightness: brightness);
        await a.go(route);
        // Scroll through, so that lower parts are laid out and checked too.
        for (var last = -1.0;;) {
          expect(t.takeException(), isNull);
          expect(contrastProblems(t), isEmpty);
          final s = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
          if (s.evaluate().isEmpty) break;
          final pos = t.state<ScrollableState>(s.first).position;
          if (pos.pixels == last) break;
          last = pos.pixels;
          pos.jumpTo((pos.pixels + 500).clamp(0, pos.maxScrollExtent));
          await a.settle();
        }
      });
      // On a very tall screen no row is cut in half by scrolling, so sizes are true.
      testWidgets('$mode: touch targets are 48 dp and have names', (t) async {
        final handle = t.ensureSemantics();
        final a = await startApp(t, world: world(), lang: lang, textScale: scale, brightness: brightness, size: const Size(392, 5000));
        await a.go(route);
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  }

  // Each screen that loads data explains a failure and recovers with one tap.
  const own = {'signin', 'code', 'onboarding', 'scan', 'about', 'privacy', 'live-check-in', 'settings', 'settings-club', 'suggest', 'external-form', 'search'};
  for (final MapEntry(key: name, value: (route, world)) in screens.entries.where((e) => !own.contains(e.key))) {
    testWidgets('$name: failed load, then try again', (t) async {
      final w = world()..broken = const Failure(FailureKind.unknown);
      final a = await startApp(t, world: w, lang: 'en');
      await a.go(route);
      expect(find.text('This page could not load'), findsWidgets);
      w.broken = null;
      await a.tap(find.text('Try again').first);
      expect(find.text('This page could not load'), findsNothing);
    });
  }

  testWidgets('empty states say what to do next', (t) async {
    final w = World()
      ..events = []
      ..external = []
      ..inbox = []
      ..posts = [];
    final a = await startApp(t, world: w, lang: 'en');
    expect(find.text('No upcoming events'), findsOneWidget);
    await a.tap('Outside ASU');
    expect(find.text('No outside events right now'), findsOneWidget);
    await a.go('/my');
    expect(find.text('Browse events'), findsOneWidget);
    await a.go('/activities');
    expect(find.text('No activities yet'), findsOneWidget);
    await a.go('/inbox');
    expect(find.text('No notifications'), findsOneWidget);
  });
}
