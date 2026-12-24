import 'dart:io';

import 'package:campus_events/app/app.dart';
import 'package:campus_events/core/providers.dart';
import 'package:campus_events/core/router/router.dart';
import 'package:campus_events/features/absence/presentation/providers.dart';
import 'package:campus_events/features/admin/presentation/providers.dart';
import 'package:campus_events/features/auth/presentation/providers.dart';
import 'package:campus_events/features/campus_map/presentation/position.dart';
import 'package:campus_events/features/campus_map/presentation/providers.dart';
import 'package:campus_events/features/channels/presentation/providers.dart';
import 'package:campus_events/features/check_in/presentation/providers.dart';
import 'package:campus_events/features/events/presentation/providers.dart';
import 'package:campus_events/features/external_events/presentation/providers.dart';
import 'package:campus_events/features/notifications/presentation/providers.dart';
import 'package:campus_events/features/organizer/data/attendance_pdf.dart';
import 'package:campus_events/features/organizer/presentation/providers.dart';
import 'package:campus_events/features/points/presentation/providers.dart';
import 'package:campus_events/features/registration/presentation/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

class FixedClock extends Clock {
  @override
  DateTime build() => now;
}

class App {
  App(this.tester, this.world, this.organizer, this.places, this.checkIn);
  final WidgetTester tester;
  final World world;
  ProviderContainer get box => ProviderScope.containerOf(tester.element(find.byType(CampusEventsApp)), listen: false);
  final FakeOrganizer organizer;
  final FakePlaces places;
  final FakeCheckIn checkIn;

  /// Called by a test to "show" a code to the camera.
  void Function(String)? camera;

  Future<void> go(String route) async {
    box.read(routerProvider).go(route);
    await settle();
  }

  Future<void> push(String route) async {
    box.read(routerProvider).push(route).ignore();
    await settle();
  }

  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(Object what) async {
    final any = what is Finder ? what : (what is Key ? find.byKey(what) : (what is IconData ? find.byIcon(what) : find.text(what as String)));
    if (any.hitTestable().evaluate().isEmpty) {
      // Lists build only what is near the screen, so scroll down to it.
      final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
      for (var i = 0; i < 12 && any.evaluate().isEmpty && list.evaluate().isNotEmpty; i++) {
        final pos = tester.state<ScrollableState>(list.last).position;
        pos.jumpTo((pos.pixels + 300).clamp(0, pos.maxScrollExtent));
        await tester.pump();
      }
      await tester.ensureVisible(any.first);
      await settle();
    }
    await tester.tap(any.hitTestable().first);
    await settle();
  }

  Future<void> type(Object where, String text) async {
    final f = where is Finder ? where : (where is Key ? find.byKey(where) : find.widgetWithText(TextFormField, where as String));
    await tester.ensureVisible(f.first);
    await tester.enterText(f.first, text);
    await tester.pump();
  }
}

var _fonts = false;
Future<void> loadFonts() async {
  if (_fonts) return;
  _fonts = true;
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(File(f).readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await l.load();
  }

  await load('Zain', ['Regular', 'Bold', 'ExtraBold'].map((w) => 'assets/fonts/Zain-$w.ttf').toList());
  await load('IBMPlexSansArabic', ['Regular', 'Medium', 'SemiBold'].map((w) => 'assets/fonts/IBMPlexSansArabic-$w.ttf').toList());
  final flutter = Platform.environment['FLUTTER_ROOT'];
  final icons = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) await load('MaterialIcons', [icons.path]);
}

/// Starts the real app: real router, themes and strings. Only the server and phone are fake.
Future<App> startApp(WidgetTester tester, {World? world, String lang = 'ar', double textScale = 1, Brightness brightness = Brightness.light, Size size = const Size(392, 850), Map<String, Object> prefs = const {}}) async {
  await tester.runAsync(loadFonts);
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  final w = world ?? World();
  SharedPreferences.setMockInitialValues({'locale': lang, ...prefs});
  final p = await SharedPreferences.getInstance();
  final organizer = FakeOrganizer(w), places = FakePlaces(w), check = FakeCheckIn(w), points = FakePoints(w), inbox = FakeNotifications(w);
  late App app;
  final overrides = <Override>[
    prefsProvider.overrideWithValue(p), clockProvider.overrideWith(FixedClock.new),
    authRepositoryProvider.overrideWithValue(FakeAuth(w)), eventsRepositoryProvider.overrideWithValue(FakeEvents(w)),
    registrationRepositoryProvider.overrideWithValue(FakeRegistrations(w)), externalRepositoryProvider.overrideWithValue(FakeExternal(w)),
    placesRepositoryProvider.overrideWithValue(places), mapsLauncherProvider.overrideWithValue(places), mapTilesProvider.overrideWithValue(() => const SizedBox.expand()),
    livePositionProvider.overrideWithValue(() async => null), channelRepositoryProvider.overrideWithValue(FakeChannel(w)), checkInRepositoryProvider.overrideWithValue(check),
    keepAwakeProvider.overrideWithValue((_) {}), scannerProvider.overrideWithValue((onCode) {
      app.camera = onCode;
      return const ColoredBox(color: Color(0xFF333333));
    }),
    positionProvider.overrideWithValue(() async => (lat: 32.0391, lng: 35.9012)), pointsRepositoryProvider.overrideWithValue(points), pointsSubmitterProvider.overrideWithValue(points),
    absenceRepositoryProvider.overrideWithValue(FakeAbsence(w)), notificationsRepositoryProvider.overrideWithValue(inbox), pushProvider.overrideWithValue(inbox),
    organizerRepositoryProvider.overrideWithValue(organizer), fileOutputProvider.overrideWithValue(organizer), attendancePdfProvider.overrideWithValue(buildAttendancePdf), adminRepositoryProvider.overrideWithValue(FakeAdmin(w)),
  ];
  app = App(tester, w, organizer, places, check);
  await tester.pumpWidget(PerUserApp(auth: FakeAuth(w), overrides: overrides, onSignedOut: () => w.calls.add('cache cleared')));
  await app.settle();
  return app;
}
