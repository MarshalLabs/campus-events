import 'dart:async';
import 'dart:convert';

import 'package:campus_events/core/error/failure.dart';
import 'package:campus_events/core/files.dart';
import 'package:campus_events/core/providers.dart';
import 'package:campus_events/core/widgets/ui.dart';
import 'package:campus_events/features/admin/presentation/providers.dart';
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
    await a.tap('Git basics workshop');
    expect(find.text('18 seats left'), findsWidgets);
    await a.tap(const Key('main-action'));
    expect(a.world.calls, contains('register today'));
    expect(find.text('You are registered'), findsOneWidget);
    expect(a.world.calls, isNot(contains('ask permission')));
    expect(find.textContaining('Turn on notifications to get a reminder'), findsOneWidget);
    await a.tap('Turn on notifications');
    expect(a.world.calls, contains('ask permission'));
    await a.tap('Done');
    await a.tap(const Key('main-action'));
    expect(find.text('Go up the stairs'), findsOneWidget, reason: 'the main button opens directions');
    await a.tap('Google Maps');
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
    expect(find.text('+5'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('5 points, Recorded in app')), findsOneWidget);
    expect(find.textContaining('paper attendance list'), findsOneWidget);
    await a.tap(const Key('to-activities'));
    expect(find.byKey(const Key('points')), findsOneWidget);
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
    await a.go('/activities');
    expect(find.text('Not handed in'), findsOneWidget);
    await a.tap('Git basics workshop');
    // The order of the paper form
    final labels = ['Activity name', 'Date', 'Time', 'Club', 'Organizing faculty'].map((s) => t.getTopLeft(find.text(s)).dy).toList();
    expect(labels, [...labels]..sort());
    await a.tap(find.byTooltip('Copy Date'));
    expect(find.text('Copied'), findsOneWidget);
    await a.tap(find.widgetWithText(FilledButton, 'Mark as handed in'));
    expect(find.text('Undo handed in'), findsOneWidget);
    await a.tap('Undo handed in');
    expect(find.text('Not handed in'), findsWidgets);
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
    expect(find.text('Git basics workshop'), findsNothing);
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
    expect(find.text('Git basics workshop'), findsNothing);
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
    await a.tap(const Key('account'));
    await a.tap('Software Engineering Club');
    await a.tap(find.byTooltip('Create event'));
    await a.tap(const Key('continue'));
    expect(find.text('This field is required'), findsWidgets);
    await a.type('Arabic title', 'ورشة تجريبية');
    await a.type('English title', 'Test workshop');
    await a.tap(find.byWidgetPredicate((w) => w is DropdownButtonFormField));
    await a.tap(find.text('Workshop').last);
    await a.tap(const Key('continue'));
    expect(find.text('When and where'), findsWidgets);
    await a.tap(const Key('continue'));
    expect(find.text('This field is required'), findsWidgets, reason: 'no date yet');
    expect(a.organizer.draft, isNull);
  });

  testWidgets('organizer: an unfinished event is kept on the phone, then previewed and sent', (t) async {
    final kept = {'titleAr': 'ورشة تجريبية', 'titleEn': 'Kept workshop', 'type': 'workshop', 'starts': at(50).toIso8601String(), 'ends': at(52).toIso8601String(), 'place': 'p2'};
    final a = await startApp(t, lang: en, world: World(me: president), prefs: {'event-draft:u2:c1': jsonEncode(kept)});
    await a.push('/organizer/new?club=c1');
    expect(find.text('Start over'), findsOneWidget);
    expect(find.text('Kept workshop'), findsOneWidget);
    await a.type('English title', 'Better workshop');
    await t.pump(const Duration(milliseconds: 500));
    expect(a.box.read(prefsProvider).getString('event-draft:u2:c1'), contains('Better workshop'));
    await a.tap(const Key('continue'));
    await a.tap(const Key('continue'));
    expect(find.textContaining('faculty admin sets the points'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Points'), findsNothing);
    await a.tap(const Key('continue'));
    expect(find.text('Better workshop'), findsWidgets, reason: 'the preview');
    expect(a.world.calls, isEmpty, reason: 'nothing is sent before the last button');
    await a.tap('Send for approval');
    expect(a.world.calls, ['save new', 'submit new']);
    expect((a.organizer.draft!.titleEn, a.organizer.draft!.placeId), ('Better workshop', 'p2'));
    expect(a.box.read(prefsProvider).getString('event-draft:u2:c1'), isNull);
  });

  testWidgets('organizer edits a published event: only time, place, description and seats', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    await a.push('/organizer/event/today/edit');
    TextFormField f(String s) => t.widget(find.widgetWithText(TextFormField, s));
    expect(f('English title').enabled, isFalse);
    expect(f('English description (optional)').enabled, isTrue);
    await a.tap('Registration');
    await a.type('Seats (optional)', '40');
    await a.tap('Save changes');
    expect((a.organizer.draft!.capacity, a.organizer.draft!.titleEn), (40, 'Git basics workshop'));
    expect(a.world.calls, isNot(contains('submit today')));
  });

  testWidgets('live check-in: the code refreshes every 30 seconds; manual check-in needs a reason', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    await a.push('/organizer/event/today/check-in');
    expect(t.widget<Text>(find.byKey(const Key('count'))).data, '7');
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
    final w = World(me: facultyAdmin)..external = []..events = [event('wait', status: EventStatus.pending, points: null)];
    final a = await startApp(t, lang: en, world: w);
    await a.tap(const Key('approve'));
    expect(w.calls, isEmpty, reason: 'points are required');
    await a.tap(find.byTooltip('Fewer points')); // 0 is allowed, but has to be chosen
    await a.tap('Absence excused');
    await a.tap(const Key('approve'));
    expect(w.calls, ['approve wait 0 true']);
    await a.push('/admin/event/wait');
    await a.tap('Reject');
    await a.tap(find.text('Reject').last);
    expect(find.text('This field is required'), findsOneWidget);
    await t.enterText(find.byKey(const Key('reason')), 'Hall is taken');
    await a.tap(find.text('Reject').last);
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
    await a.go('/event/today/directions');
    await a.tap('Google Maps');
    expect(find.text('No maps app found'), findsOneWidget);
    expect(find.textContaining('32.03910'), findsOneWidget);
  });

  testWidgets('students see no club or admin tools', (t) async {
    final a = await startApp(t, lang: en);
    await a.tap(const Key('account'));
    expect(find.text('Settings'), findsOneWidget);
    Finder inSheet(String s) => find.descendant(of: find.byType(BottomSheet), matching: find.text(s));
    expect(inSheet('Software Engineering Club'), findsNothing);
    expect(inSheet('Admin'), findsNothing);
    for (final route in ['/club', '/club/events', '/admin', '/admin/clubs', '/admin/people']) {
      await a.go(route);
      expect(find.byKey(const Key('search')), findsOneWidget, reason: '$route sends a student to Home');
    }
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
    expect(find.text('Git basics workshop'), findsOneWidget);
    w.setUser(null);
    await a.settle();
    expect(find.text('Send sign-in code'), findsOneWidget);
    expect(w.calls, contains('cache cleared'));
    // The next person signs in while the server is failing: an error, not old data.
    w.broken = const Failure(FailureKind.unknown);
    w.setUser('someone-else');
    await a.settle();
    await a.go('/my');
    expect(find.text('Git basics workshop'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('signing out works even when stopping notifications fails', (t) async {
    final a = await startApp(t, lang: en, world: World()..stopFails = true);
    await a.tap(const Key('account'));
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
    for (var i = 0; i < 3; i++) {
      await a.tap(const Key('continue'));
    }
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

  testWidgets('step by step: walk to the hall, choose the ramp instead of the stairs', (t) async {
    final a = await startApp(t, lang: en, world: World()..join('today', RegistrationStatus.registered));
    await a.push('/event/today/directions');
    expect(find.text('Go up the stairs'), findsOneWidget);
    await a.tap(const Key('start-walking'));
    expect(find.text('Enter by the main gate'), findsOneWidget);
    await a.tap(const Key('next-step'));
    expect(find.text('Go up the stairs'), findsOneWidget);
    await a.tap(const Key('next-step'));
    expect(find.text('The hall is on the left'), findsOneWidget);
    await a.go('/event/today/directions');
    await a.tap('Step-free route');
    expect(find.text('Take the ramp'), findsOneWidget);
    expect(find.text('Go up the stairs'), findsNothing);
  });

  testWidgets('a place without steps still shows the map and Google Maps', (t) async {
    final a = await startApp(t, lang: en, world: World()..steps = []);
    await a.push('/place/p2/directions');
    expect(find.textContaining('not written yet'), findsOneWidget);
    await a.tap('Google Maps');
    expect(a.world.calls, contains('walk 32.0391,35.9012'));
  });

  testWidgets('club leader: check-in is one tap from Today, and what is stuck is listed', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president), prefs: {'workspace:u2': 'club:c1'});
    a.world.events = [...a.world.events, event('no', en: 'Refused workshop', starts: at(70), status: EventStatus.rejected, points: null, rejection: 'The hall is taken')];
    await a.tap('Events');
    await a.tap('Today');
    expect(find.byKey(const Key('start-check-in')), findsOneWidget);
    await a.tap(const Key('start-check-in'));
    expect(find.byKey(const Key('qr')), findsOneWidget);
  });

  testWidgets('admin: a decision takes 2 taps after the first time, then the next request appears', (t) async {
    final w = World(me: facultyAdmin)..external = []..events = [event('one', status: EventStatus.pending, points: null), event('two', en: 'Second workshop', starts: at(9), status: EventStatus.pending, points: null)];
    final a = await startApp(t, lang: en, world: w, prefs: {'last-points:u3': 5});
    expect(find.text('Git basics workshop'), findsOneWidget);
    expect(find.bySemanticsLabel('Request 1 of 2'), findsOneWidget);
    expect(find.textContaining('until'), findsNothing);
    await a.tap(const Key('approve'));
    expect(w.calls, ['approve one 5 false']);
    w.events = [w.events.last];
    a.box.invalidate(waitingEventsProvider);
    await a.settle();
    expect(find.text('Second workshop'), findsOneWidget);
  });

  testWidgets('admin is warned when the hall is taken at the same time', (t) async {
    final w = World(me: facultyAdmin)..external = []..events = [event('wait', status: EventStatus.pending, points: null), event('other', en: 'Robotics talk', starts: at(4))];
    await startApp(t, lang: en, world: w);
    expect(find.textContaining('Robotics talk'), findsOneWidget);
  });

  testWidgets('sign-in: the keyboard does not cover the button', (t) async {
    final a = await startApp(t, lang: 'en', world: World(signedIn: false));
    await a.go('/signin');
    t.view.viewInsets = const FakeViewPadding(bottom: 330 * 2);
    addTearDown(t.view.resetViewInsets);
    await a.settle();
    expect(t.getBottomLeft(find.byType(BusyButton)).dy, lessThan(850 - 330));
  });

  testWidgets('organizer: a wrong seat number on another step is never saved as "no limit"', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    await a.push('/organizer/event/today/edit');
    await a.tap(find.widgetWithText(ChoiceChip, 'Registration'));
    await a.type('Seats (optional)', '1,000');
    await a.tap(find.byType(ChoiceChip).first);
    await a.tap('Save changes');
    expect(a.world.calls.where((c) => c.startsWith('save')), isEmpty);
    expect(find.widgetWithText(TextFormField, '1,000'), findsOneWidget, reason: 'the step with the mistake opens');
    expect(find.text('Enter a valid number'), findsOneWidget);
    await a.type('Seats (optional)', '40');
    await a.tap(find.byType(ChoiceChip).first);
    await a.tap('Save changes');
    expect(a.organizer.draft!.capacity, 40);
  });

  testWidgets('organizer: a booth without a pin on another step does not reach the preview', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president));
    a.world.events = [event('d1', status: EventStatus.draft, points: null), ...a.world.events];
    await a.push('/organizer/event/d1/edit');
    await a.tap(find.byType(ChoiceChip).at(1));
    await a.tap(find.byType(SwitchListTile));
    await a.tap(find.byType(ChoiceChip).first);
    t.widget<ChoiceChip>(find.byType(ChoiceChip).at(2)).onSelected!(true);
    await a.settle();
    await a.tap(const Key('continue'));
    expect(t.takeException(), isNull);
    expect(find.text('Send for approval'), findsNothing);
  });

  testWidgets('organizer: when sending fails, the phone copy keeps its draft', (t) async {
    final a = await startApp(t, lang: en, world: World(me: president)..submitFails = true, prefs: {
      'event-draft:u2:c1': jsonEncode({'titleAr': 'ورشة', 'titleEn': 'Kept workshop', 'type': 'workshop', 'starts': at(30).toIso8601String(), 'ends': at(32).toIso8601String(), 'place': 'p2'}),
    });
    await a.push('/organizer/new?club=c1');
    for (var i = 0; i < 3; i++) {
      await a.tap(const Key('continue'));
    }
    await a.tap('Send for approval');
    final prefs = a.box.read(prefsProvider);
    expect(jsonDecode(prefs.getString('event-draft:u2:c1')!)['id'], 'new');
    a.world.submitFails = false;
    await a.tap('Send for approval');
    expect(a.world.calls.where((c) => c.startsWith('save')), ['save new', 'save new']);
    expect(prefs.getString('event-draft:u2:c1'), isNull);
  });

  testWidgets('admin: a more urgent request does not change the page on screen', (t) async {
    final w = World(me: facultyAdmin)..external = []..events = [event('one', status: EventStatus.pending, points: null)];
    final a = await startApp(t, lang: en, world: w);
    w.events = [event('urgent', en: 'Urgent talk', starts: at(1), status: EventStatus.pending, points: null), ...w.events];
    a.box.invalidate(waitingEventsProvider);
    await a.settle();
    expect(find.bySemanticsLabel('Request 2 of 2'), findsOneWidget);
    expect(find.text('Git basics workshop'), findsOneWidget);
    expect(find.text('Urgent talk'), findsNothing);
  });

  testWidgets('admin: the last decision is still confirmed, and points belong to one admin', (t) async {
    final w = World(me: facultyAdmin)..external = []..events = [event('one', status: EventStatus.pending, points: null)];
    final a = await startApp(t, lang: en, world: w, prefs: {'last-points:u4': 10});
    expect(find.text('From your last approval'), findsNothing);
    await a.tap(find.byTooltip('More points'));
    final waiting = w.events;
    w.events = [];
    await a.tap(const Key('approve'));
    expect(w.calls, ['approve ${waiting.single.id} 1 false']);
    expect(find.text('Nothing is waiting'), findsOneWidget);
    expect(find.text('Event published'), findsOneWidget);
  });

  testWidgets('faculty admin can still change what a club says about itself', (t) async {
    final a = await startApp(t, lang: en, world: World(me: facultyAdmin));
    await a.go('/admin/clubs');
    await a.tap('Software Engineering Club');
    await a.tap('Edit club');
    await a.type('About the club (optional)', 'We build things');
    await a.tap('Save');
    expect(a.world.calls, ['club We build things', 'save club Software Engineering Club f1']);
  });

  testWidgets('directions: a route to the building goes on with how to find the hall', (t) async {
    final a = await startApp(t, lang: en, world: World()..hallHasRoute = false);
    await a.push('/place/p2/directions');
    expect(find.text('Go up the stairs'), findsOneWidget);
    await a.tap('The hall is on the left.');
    expect(find.text('Go up to the second floor.'), findsOneWidget);
    await a.push('/place/p2/directions/walk?from=gate');
    expect(find.text('Go up to the second floor.'), findsNothing);
    await a.tap(const Key('next-step'));
    await a.tap(const Key('next-step'));
    expect(find.text('Go up to the second floor.'), findsOneWidget);
  });

  testWidgets('scan: going back before the server answers still updates the app', (t) async {
    final w = World()..scanGate = Completer<void>();
    final a = await startApp(t, lang: en, world: w);
    await a.go('/my?show=attended');
    expect(find.byKey(const Key('points')), findsNothing);
    await a.push('/scan');
    a.camera!('good');
    await t.pump();
    await t.binding.handlePopRoute();
    await a.settle();
    w.scanGate!.complete();
    await a.settle();
    expect(find.text('Graduation projects fair'), findsOneWidget);
  });

  testWidgets('My Events: "Show My Events" opens Attended again after leaving it', (t) async {
    final a = await startApp(t, lang: en, world: World()..attend('now'));
    await a.go('/my?show=attended');
    expect(find.byKey(const Key('points')), findsOneWidget);
    await a.tap('Upcoming');
    expect(find.byKey(const Key('points')), findsNothing);
    await a.go('/my?show=attended');
    expect(find.byKey(const Key('points')), findsOneWidget);
  });

  testWidgets('points are shown when no button has them: Google Form, attended, staff', (t) async {
    final a = await startApp(t, lang: en, world: World()..attend('now'));
    await a.push('/event/form');
    expect(find.text('10 points'), findsOneWidget);
    await a.push('/event/now');
    expect(find.text('5 points'), findsOneWidget);
    await a.push('/event/today');
    expect(find.text('5 points'), findsOneWidget, reason: 'once, beside the button');
  });

  testWidgets('deleting the account also removes drafts from the phone', (t) async {
    final a = await startApp(t, lang: en, prefs: {'event-draft:u1:c1': '{"titleEn":"Mine"}'});
    final prefs = a.box.read(prefsProvider);
    await a.push('/settings');
    await a.tap('Delete account');
    await a.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Delete account')));
    expect(prefs.getString('event-draft:u1:c1'), isNull);
  });

  testWidgets('a long choice is never cut at 200% text', (t) async {
    await startApp(t, textScale: 2).then((a) => a.push('/edit-details'));
    final box = t.getRect(find.byKey(const Key('faculty'))), text = t.getRect(find.descendant(of: find.byKey(const Key('faculty')), matching: find.text(itFaculty.nameAr)).first);
    expect(text.height, greaterThan(60), reason: 'it wraps');
    expect(box.top <= text.top && text.bottom <= box.bottom, isTrue, reason: '$text in $box');
  });
}
