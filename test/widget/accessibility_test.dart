import 'package:campus_events/core/router/router.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app.dart';
import 'screens_test.dart' show screens;

/// What TalkBack, keyboard and "Remove animations" users depend on.
void main() {
  for (final MapEntry(key: name, value: (route, world)) in screens.entries) {
    for (final lang in ['ar', 'en']) {
      testWidgets('$name $lang: has a title, and is read in the order it is seen', (t) async {
        final handle = t.ensureSemantics();
        final a = await startApp(t, world: world(), lang: lang, size: const Size(392, 3000));
        await a.go(route);
        final nodes = t.semantics.simulatedAccessibilityTraversal().toList();
        if (name != 'signin' && name != 'search') expect(nodes.where((n) => n.getSemanticsData().flagsCollection.isHeader), isNotEmpty, reason: '$lang: no heading');
        Rect place(SemanticsNode n) {
          var r = n.rect;
          for (SemanticsNode? p = n; p != null; p = p.parent) {
            if (p.transform != null) r = MatrixUtils.transformRect(p.transform!, r);
          }
          return r;
        }

        final wrong = <String>[];
        for (var i = 1; i < nodes.length; i++) {
          final before = place(nodes[i - 1]), next = place(nodes[i]);
          final sameRow = next.center.dy > before.top && next.center.dy < before.bottom || before.center.dy > next.top && before.center.dy < next.bottom;
          final back = sameRow ? (lang == 'ar' ? next.left >= before.right : next.right <= before.left) : next.center.dy < before.center.dy;
          if (back) wrong.add('"${nodes[i - 1].label}" then "${nodes[i].label}"');
        }
        expect(wrong, isEmpty, reason: '$lang reading order');
        handle.dispose();
      });
    }
  }

  testWidgets('holding a tab shows its name large', (t) async {
    await startApp(t, lang: 'en', textScale: 2);
    await t.longPress(find.text('My Events'));
    await t.pump(const Duration(milliseconds: 500));
    final names = find.text('My Events').evaluate().map((e) => t.getSize(find.byWidget(e.widget)).height).toList()..sort();
    expect(names.length, 2);
    expect(names.last, greaterThan(names.first * 1.6));
  });

  testWidgets('a keyboard reaches the main action, and shows where it is', (t) async {
    final a = await startApp(t, lang: 'en');
    await a.go('/event/form');
    final button = find.byKey(const Key('main-action'));
    bool focused() => Focus.of(t.element(find.descendant(of: button, matching: find.byType(Text)).first)).hasPrimaryFocus;
    for (var i = 0; i < 25 && !focused(); i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
    }
    expect(focused(), isTrue);
    await t.pump(const Duration(milliseconds: 300));
    final ring = t.widget<Material>(find.descendant(of: button, matching: find.byType(Material)).first).shape! as OutlinedBorder;
    expect(ring.side.width, 3);
  });

  testWidgets('"Remove animations" removes them', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final a = await startApp(t, lang: 'en');
    a.box.read(routerProvider).push('/event/form').ignore();
    await t.pump();
    await t.pump(const Duration(milliseconds: 20));
    final x = t.getTopLeft(find.byKey(const Key('main-action')));
    await a.settle();
    expect((t.getTopLeft(find.byKey(const Key('main-action'))) - x).distance, lessThan(1));
  });
}
