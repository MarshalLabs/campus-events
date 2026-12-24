@Tags(['shots'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app.dart';
import '../support/fakes.dart';
import '../support/target_world.dart';
import 'screens_test.dart' show screens;

Future<void> _save(WidgetTester t, String file, Size size) async {
  final layer = t.binding.renderViews.first.debugLayer! as OffsetLayer;
  await t.runAsync(() async {
    final img = await layer.toImage(Offset.zero & size * 2);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    File(file)
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Draws every screen to an image, to look at and to put in docs/screens:
/// flutter test test/widget/shots_test.dart --run-skipped
void main() {
  for (final MapEntry(key: name, value: (route, world)) in screens.entries) {
    for (final (lang, dark, scale, folder) in const [('ar', false, 1.0, 'screens'), ('en', true, 1.0, 'screens'), ('ar', false, 2.0, 'screens/large-text')]) {
      testWidgets('$name $lang $scale', (t) async {
        final a = await startApp(t, world: world(), lang: lang, textScale: scale, brightness: dark ? Brightness.dark : Brightness.light);
        await a.go(route);
        await _save(t, 'docs/$folder/$name-$lang.png', const Size(392, 850));
      });
    }
  }

  // The same screens as the pictures in docs/redesign/target, at the same size.
  final target = <String, (String, World Function(), String, bool, Future<void> Function(App)?)>{
    'home': ('/home', targetStudent, 'ar', false, null), 'home-dark': ('/home', targetStudent, 'ar', true, null), 'home-english': ('/home', targetStudent, 'en', false, null),
    'event': ('/event/poem', targetStudent, 'ar', false, null), 'attended': ('/my?show=attended', targetAttended, 'ar', false, null),
    'directions': ('/event/git/directions', targetStudent, 'ar', false, null), 'step': ('/event/git/directions/walk?from=gate', targetStudent, 'ar', false, (a) => a.tap(const Key('next-step'))),
    'checked-in': ('/scan', targetStudent, 'ar', false, (a) async {
      a.camera!('good');
      await a.settle();
    }),
    'club': ('/club', targetClub, 'ar', false, null), 'admin': ('/admin', targetAdmin, 'ar', false, null),
    // No target picture, but only seen after a tap.
    'account-sheet': ('/home', targetClub, 'ar', false, (a) => a.tap(const Key('account'))), 'reject-sheet': ('/admin', targetAdmin, 'ar', false, (a) => a.tap('رفض')),
    'request-list': ('/admin', targetAdmin, 'ar', false, (a) => a.tap(const Key('request-list'))), 'home-outside': ('/home', World.new, 'ar', false, (a) => a.tap('خارج الجامعة')),
  };
  for (final MapEntry(key: name, value: (route, world, lang, dark, act)) in target.entries) {
    testWidgets('target $name', (t) async {
      const size = Size(390, 844);
      final a = await startApp(t, world: world(), lang: lang, size: size, brightness: dark ? Brightness.dark : Brightness.light, prefs: {'last-points:${world().me.id}': 5, if (name == 'club') 'workspace:u2': 'club:c1'});
      await a.push(route);
      if (!route.startsWith('/event') && route != '/scan') await a.go(route);
      if (act != null) await act(a);
      await _save(t, 'docs/redesign/after/$name.png', size);
    });
  }
}
