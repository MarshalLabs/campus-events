import 'package:campus_events/core/error/failure.dart';
import 'package:campus_events/core/files.dart';
import 'package:campus_events/core/widgets/ui.dart';
import 'package:campus_events/features/auth/domain/auth.dart';
import 'package:campus_events/features/events/domain/event.dart';
import 'package:campus_events/features/external_events/domain/external_event.dart';
import 'package:campus_events/features/registration/domain/registration.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../support/app.dart';
import '../support/fakes.dart';

class Browser extends UrlLauncherPlatform with MockPlatformInterfaceMixin {
  final opened = <String>[];
  @override
  LinkDelegate? get linkDelegate => null;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    return true;
  }
}

void main() {
  late Browser browser;
  setUp(() => UrlLauncherPlatform.instance = browser = Browser());
  const en = 'en';

  testWidgets('new student: number, code, onboarding, Home', (t) async {
    final a = await startApp(t, lang: en, world: World(me: const Profile(id: 'n', studentNumber: '900000009'), signedIn: false));
    expect(find.text('Student project, pilot version'), findsOneWidget);
    await a.tap('Send sign-in code');
    expect(find.text('Enter your university number, digits only'), findsOneWidget);
    await a.type(const Key('login'), '900000009');
    await a.tap('Send sign-in code');
    expect(a.world.calls, contains('code 900000009@students.asu.edu.jo'));
    await a.type(const Key('code'), '000000');
    await a.tap('Sign in');
    expect(find.textContaining('The code is wrong or has expired'), findsOneWidget);
    await a.type(const Key('code'), '123456');
    await a.tap('Sign in');
    expect(find.text('Set up your account'), findsOneWidget);
    await a.tap('Start');
    expect(find.text('Enter your full name'), findsOneWidget);
    await a.type(const Key('name'), 'Test Student');
    await a.tap(const Key('faculty'));
    await a.tap(find.text('Faculty of Art and Design').last);
    await a.tap('Start');
    expect(find.text('Happening now'), findsOneWidget);
    expect((a.world.me.fullName, a.world.me.facultyId), ('Test Student', 'f2'));
  });

  testWidgets('register in 2 taps from Home; notifications are asked for once, with a reason', (t) async {
    final a = await startApp(t, lang: en);
    await a.tap('Introduction to cybersecurity');
    expect(find.text('18 seats left'), findsWidgets);
    await a.tap(const Key('main-action'));
    expect(a.world.calls, contains('register today'));
    expect(find.text('You are registered'), findsOneWidget);
    expect(a.world.calls, isNot(contains('ask permission')));
    expect(find.textContaining('Turn on notifications to get a reminder'), findsOneWidget);
    await a.tap('Turn on notifications');
    expect(a.world.calls, contains('ask permission'));
    await a.tap('Done');
    expect(find.text('Get directions'), findsOneWidget);
    await a.tap(const Key('main-action'));
    expect(a.world.calls, contains('walk 32.0391,35.9012'));
  });

  testWidgets('full event: join the waitlist, then leave it', (t) async {
    final a = await startApp(t, lang: en, prefs: {'asked_notifications': true});
    await a.go('/event/full');
    await a.tap('Join the waitlist');
    expect(find.text('You are on the waitlist'), findsOneWidget);
    await a.tap('Done');
    await a.tap('Leave the waitlist');
    await a.tap(find.widgetWithText(FilledButton, 'Leave the waitlist'));
    expect(a.world.mine, isEmpty);
  });

  testWidgets('Google Form: shows the address, asks on return, says the club manages seats', (t) async {
    final a = await startApp(t, lang: en, prefs: {'asked_notifications': true});
    await a.go('/event/form');
    expect(find.text('The club manages seats in its Google Form'), findsOneWidget);
    await a.tap(const Key('main-action'));
    expect(find.textContaining('docs.google.com'), findsOneWidget);
    await a.tap('Open form');
    expect(browser.opened.single, 'https://docs.google.com/forms/d/e/example');
    expect(a.world.calls, isNot(contains('register form external')));
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await a.settle();
    expect(find.text('Did you finish registering?'), findsOneWidget);
    await a.tap('Yes');
    expect(a.world.calls, contains('register form external'));
  });

  testWidgets('scan: saved with points; the camera is ignored after the first code', (t) async {
    final a = await startApp(t, lang: en);
    await a.push('/scan');
    a.camera!('good');
    a.camera!('good');
    await a.settle();
    expect(a.world.calls.where((c) => c.startsWith('scan')).length, 1);
    expect(find.text('You are checked in'), findsOneWidget);
    expect(find.text('5 points · Recorded in app'), findsOneWidget);
    await a.tap(const Key('to-activities'));
    expect(find.text('Activities'), findsOneWidget);
    expect(find.text('Graduation projects fair'), findsOneWidget);
  });

  testWidgets('scan: every refusal explains itself and can be retried', (t) async {
    final w = World()..scanError = const Failure(FailureKind.tokenExpired);
    final a = await startApp(t, lang: en, world: w);
    await a.push('/scan');
    a.camera!('old');
    await a.settle();
    expect(find.text('This code has expired. Scan the one on the screen now.'), findsOneWidget);
    w.scanError = const Failure(FailureKind.alreadyCheckedIn);
    await a.tap('Scan again');
    a.camera!('again');
    await a.settle();
    expect(find.text('You are already checked in'), findsOneWidget);
  });

  testWidgets('location is requested only when the event needs it, after a reason', (t) async {
    final a = await startApp(t, lang: en, world: World()..scanError = const Failure(FailureKind.locationRequired));
    await a.push('/scan');
    a.camera!('near');
    await a.settle();
    expect(find.textContaining('Your location is used once'), findsOneWidget);
    await a.tap('Continue');
    expect(a.world.calls, contains('scan near 32.0391'));
  });

  testWidgets('activities: copy a field, mark as submitted, undo', (t) async {
    final w = World()..attend('today');
    final a = await startApp(t, lang: en, world: w);
    await a.push('/activities');
    expect(find.text('Not submitted on paper'), findsOneWidget);
    await a.tap('Introduction to cybersecurity');
    // The order of the paper form
    final labels = ['Activity name', 'Date', 'Time', 'Club', 'Organizing faculty'].map((s) => t.getTopLeft(find.text(s)).dy).toList();
    expect(labels, [...labels]..sort());
    await a.tap(find.byTooltip('Copy Date'));
    expect(find.text('Copied'), findsOneWidget);
    await a.tap(find.widgetWithText(FilledButton, 'Submitted on paper'));
    expect(find.text('Undo submitted'), findsOneWidget);
    await a.tap('Undo submitted');
    expect(find.text('Not submitted on paper'), findsOneWidget);
  });

  testWidgets('absence: warning first, then add a lecture', (t) async {
    final w = World()..join('today', RegistrationStatus.registered);
    final a = await startApp(t, lang: en, world: w);
    await a.push('/event/today/absence');
    expect(find.textContaining('excused only when the university accepts the signed form'), findsOneWidget);
    await a.tap('Add lecture');
    await a.tap('Save');
    expect(find.text('This field is required'), findsNWidgets(3));
    await a.type('Course name', 'Networks');
    await a.type('Course number', '101');
    await a.type("Lecturer's name", 'Dr. Example');
    await a.tap('Save');
    expect(find.text('Networks'), findsOneWidget);
    await a.push('/event/form/absence');
    expect(find.text('This event does not excuse absence'), findsOneWidget);
  });

  testWidgets('outside events stay apart from campus events; the site address comes before the browser', (t) async {
    final a = await startApp(t, lang: en);
    expect(find.text('Smart cities hackathon'), findsNothing);
    await a.tap('Outside ASU');
    expect(find.text('Smart cities hackathon'), findsNWidgets(2));
    expect(find.text('Introduction to cybersecurity'), findsNothing);
    await a.push('/external/x1');
    expect(find.text('Organized outside ASU. The university does not manage registration.'), findsOneWidget);
    await a.tap('Open official website');
    expect(browser.opened, isEmpty);
    expect(find.textContaining('hackathon.example.org'), findsWidgets);
    await a.tap('Open website');
    expect(browser.opened, ['https://hackathon.example.org/apply']);
    await a.tap(find.byTooltip('Save'));
    expect(a.world.saved.single.id, 'x1');
    await a.push('/external/x2');
    expect(find.text('Open official website'), findsNothing);
    expect(find.text('Registration closed'), findsWidgets);
  });

  testWidgets('search covers both kinds, each under its own heading', (t) async {
    final a = await startApp(t, lang: en);
    await a.tap(const Key('search'));
    expect(find.text('On campus'), findsOneWidget);
    await a.settle();
    await t.enterText(find.byType(TextField), 'Smart');
    await a.settle();
    expect(find.text('On campus'), findsNothing);
    final heading = t.getTopLeft(find.text('Outside ASU'));
    expect(find.text('Smart cities hackathon'), findsNWidgets(2));
    expect(heading.dy, lessThan(t.getTopLeft(find.text('Smart cities hackathon').first).dy));
    expect(find.text('Introduction to cybersecurity'), findsNothing);
    await t.enterText(find.byType(TextField), 'zzz');
    await a.settle();
    expect(find.text('No results'), findsOneWidget);
  });

  testWidgets('channel: students read, organizers post; reading clears the count', (t) async {
    final w = World()..join('today', RegistrationStatus.registered);
    final a = await startApp(t, lang: en, world: w);
    await a.push('/event/today/channel');
    expect(find.text('Place changed: Hall 201'), findsOneWidget);
    expect(find.text('New post'), findsNothing);
    expect(w.unread, isEmpty);

  });

  testWidgets('organizer sends an alert with a file; a file over 10 MB is refused', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    await a.push('/event/today/channel');
    await a.tap('New post');
    await a.tap(find.text('Alert').last);
    await a.type('Post text', 'Bring your laptop');
    await a.type('Link (optional)', 'http://unsafe.example');
    await a.tap('Send alert');
    expect(find.text('Enter a full link that starts with ${ltr('https://')}'), findsOneWidget);
    await a.type('Link (optional)', '');
    await a.tap('Send alert');
    expect(a.world.calls, contains('post alert Bring your laptop'));
    expect(ChosenFile(name: 'a.PDF', size: 1, read: () async => Uint8List(0)).mime, 'application/pdf');
    expect(ChosenFile(name: 'a.exe', size: 1, read: () async => Uint8List(0)).mime, isNull);
  });

  testWidgets('organizer: form checks, points are not editable, then sends for approval', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    await a.go('/profile');
    await a.tap('Cybersecurity Club');
    await a.tap('Create event');
    await a.tap('Send for approval');
    expect(a.organizer.draft, isNull);
    expect(find.text('This field is required'), findsWidgets);
    expect(find.textContaining('faculty admin sets the points'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Points'), findsNothing);
  });

  testWidgets('organizer edits a published event: only time, place, description and seats', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    await a.push('/organizer/event/today/edit');
    TextFormField f(String s) => t.widget(find.widgetWithText(TextFormField, s));
    expect(f('English title').enabled, isFalse);
    expect(f('English description (optional)').enabled, isTrue);
    await a.type('Seats (optional)', '40');
    await a.tap('Save changes');
    expect((a.organizer.draft!.capacity, a.organizer.draft!.titleEn), (40, 'Introduction to cybersecurity'));
    expect(a.world.calls, isNot(contains('submit today')));
  });

  testWidgets('live check-in: the code refreshes every 30 seconds; manual check-in needs a reason', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    await a.push('/organizer/event/today/check-in');
    expect(find.text('7 checked in'), findsOneWidget);
    final before = a.checkIn.tokens;
    await t.pump(const Duration(seconds: 31));
    expect(a.checkIn.tokens, before + 1);
    await a.tap('Check in by hand');
    await a.type('University number', '٩٠٠');
    await a.tap('Check in student');
    expect(a.world.calls, isEmpty);
    await a.type('Reason', 'No camera');
    await a.tap('Check in student');
    expect(a.world.calls, ['manual 900 No camera']);
  });

  testWidgets('roster: CSV and PDF', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    await a.push('/organizer/event/today/roster');
    expect(find.text('2 of 2 attended'), findsOneWidget);
    expect(find.byTooltip('Reverse points'), findsNothing); // organizers cannot
    await a.tap('Export CSV');
    expect(a.organizer.csv, contains('900000002'));
    await t.runAsync(() async {
      await t.tap(find.text('Print PDF'));
      for (var i = 0; i < 100 && a.world.calls.isEmpty; i++) {
        await t.pump();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    expect(a.world.calls.single, 'pdf attendance-2026-12-24.pdf true');
  });

  testWidgets('faculty admin approves with points and the absence label, or rejects with a reason', (t) async {
    final w = World(me: facultyAdmin)..events = [event('wait', status: EventStatus.pending, points: null)];
    final a = await startApp(t, lang: en, world: w);
    await a.push('/admin');
    await a.tap('Introduction to cybersecurity');
    await a.tap('Approve');
    await a.tap('Approve and publish');
    expect(w.calls, isEmpty, reason: 'points are required');
    await a.type(find.descendant(of: find.byKey(const Key('points')), matching: find.byType(TextFormField)), '0');
    await a.tap('Absence excused');
    await a.tap('Approve and publish');
    expect(w.calls, ['approve wait 0 true']);
    await a.push('/admin/event/wait');
    await a.tap('Reject');
    await a.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Reject')));
    expect(find.text('This field is required'), findsOneWidget);
    await t.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), 'Hall is taken');
    await a.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Reject')));
    expect(w.calls.last, 'reject wait Hall is taken');
  });

  testWidgets('admin checks a club suggestion before publishing it', (t) async {
    final w = World(me: facultyAdmin)..external = [outside('s1', status: ExternalStatus.pending, clubId: 'c1')];
    final a = await startApp(t, lang: en, world: w);
    await a.push('/admin/external/s1');
    await a.tap(find.widgetWithText(FilledButton, 'Approve and publish'));
    expect(find.textContaining('check that the organizer is real'), findsNWidgets(2));
    await a.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Approve and publish')));
    expect(w.calls, ['review s1 true null']);
  });

  testWidgets('no maps app: the location can still be copied', (t) async {
    final a = await startApp(t, lang: en, world: World()..join('today', RegistrationStatus.registered));
    a.places.hasMaps = false;
    await a.go('/event/today');
    await a.tap(const Key('main-action'));
    expect(find.text('No maps app found'), findsOneWidget);
    expect(find.textContaining('32.03910'), findsOneWidget);
  });

  testWidgets('students see no club or admin tools', (t) async {
    final a = await startApp(t, lang: en);
    await a.go('/profile');
    expect(find.text('Club tools'), findsNothing);
    expect(find.text('Admin tools'), findsNothing);
    await a.push('/event/today');
    expect(find.text('Manage event'), findsNothing);
  });

  testWidgets('delete account asks first, then signs out', (t) async {
    final a = await startApp(t, lang: en);
    await a.go('/profile');
    await a.tap('Delete account');
    expect(a.world.calls, isEmpty);
    await a.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Delete account')));
    expect(a.world.calls, ['push stop', 'delete account', 'cache cleared']);
    expect(find.text('Send sign-in code'), findsOneWidget);
  });

  testWidgets('switching language changes text and direction at once', (t) async {
    final a = await startApp(t);
    await a.go('/profile');
    expect(Directionality.of(t.element(find.text('الإعدادات'))), TextDirection.rtl);
    await a.tap('English');
    expect(Directionality.of(t.element(find.text('Settings'))), TextDirection.ltr);
  });

  testWidgets('the next person on the same phone never sees the last one\'s events', (t) async {
    final w = World()..join('today', RegistrationStatus.registered);
    final a = await startApp(t, lang: en, world: w);
    await a.go('/my');
    expect(find.text('Introduction to cybersecurity'), findsOneWidget);
    w.setUser(null);
    await a.settle();
    expect(find.text('Send sign-in code'), findsOneWidget);
    expect(w.calls, contains('cache cleared'));
    // The next person signs in while the server is failing: an error, not old data.
    w.broken = const Failure(FailureKind.unknown);
    w.setUser('someone-else');
    await a.settle();
    await a.go('/my');
    expect(find.text('Introduction to cybersecurity'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('signing out works even when stopping notifications fails', (t) async {
    final a = await startApp(t, lang: en, world: World()..stopFails = true);
    await a.go('/profile');
    await a.tap('Sign out');
    await a.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Sign out')));
    expect(find.text('Send sign-in code'), findsOneWidget);
  });

  testWidgets('edit details: the current values are there and can change', (t) async {
    final a = await startApp(t, lang: en);
    await a.go('/profile');
    await a.tap('Edit details');
    await a.type(const Key('name'), 'New Name');
    await a.tap('Workshop');
    await a.tap('Save changes');
    expect(a.world.me.fullName, 'New Name');
    expect(find.text('Details saved'), findsOneWidget);
  });

  testWidgets('Google Form: "Not yet" is not a dead end', (t) async {
    final a = await startApp(t, lang: en);
    await a.push('/event/form');
    await a.tap('I sent the form');
    await a.tap('Not yet');
    await a.tap('I sent the form');
    await a.tap('Yes');
    expect(a.world.mine['form']?.status, RegistrationStatus.registered);
  });

  testWidgets('organizer: a failed submission does not make a second draft', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president)..submitFails = true);
    a.world.events = [event('d1', status: EventStatus.draft, points: null), ...a.world.events];
    await a.push('/organizer/event/d1/edit');
    await a.tap('Send for approval');
    await a.tap('Send for approval');
    expect(a.world.calls.where((c) => c.startsWith('save')), ['save d1', 'save d1']);
  });

  testWidgets('organizer: a waiting event can be saved, not sent again', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    a.world.events = [event('p1', status: EventStatus.pending, points: null), ...a.world.events];
    await a.push('/organizer/event/p1/edit');
    expect(find.text('Send for approval'), findsNothing);
    await a.tap('Save changes');
    expect(a.world.calls, ['save p1']);
    expect(find.text('Changes saved. The event is still waiting for approval.'), findsOneWidget);
  });
}
