@Tags(['shots'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app.dart';
import 'screens_test.dart' show screens;

/// Draws every screen to an image, to look at and to put in docs/screens:
/// flutter test test/widget/shots_test.dart --run-skipped
void main() {
  for (final MapEntry(key: name, value: (route, world)) in screens.entries) {
    for (final (lang, dark) in const [('ar', false), ('en', true)]) {
      testWidgets('$name $lang', (t) async {
        final a = await startApp(t, world: world(), lang: lang, brightness: dark ? Brightness.dark : Brightness.light);
        await a.go(route);
        final layer = t.binding.renderViews.first.debugLayer! as OffsetLayer;
        await t.runAsync(() async {
          final img = await layer.toImage(Offset.zero & const Size(784, 1700));
          final png = await img.toByteData(format: ui.ImageByteFormat.png);
          File('docs/screens/$name-$lang.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
      });
    }
  }
}
