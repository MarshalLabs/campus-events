import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

/// Compares every visible text with the colour painted behind it. Flutter's own
/// guideline guesses both from pixels and misreads short or thin Arabic text.
/// See-through text means a disabled control, which WCAG leaves out.
List<String> contrastProblems(WidgetTester t) {
  final problems = <String>{};
  for (final e in find.byType(RichText).evaluate()) {
    Color? behind;
    e.visitAncestorElements((a) {
      final c = switch (a.widget) {
        Material(:final color?, :final type) when type != MaterialType.transparency => color,
        ColoredBox(:final color) => color,
        DecoratedBox(decoration: BoxDecoration(:final color?)) => color,
        DecoratedBox(decoration: ShapeDecoration(:final color?)) => color,
        Ink(decoration: BoxDecoration(:final color?)) => color,
        Ink(decoration: ShapeDecoration(:final color?)) => color,
        _ => null,
      };
      if (c != null && c.a > 0.99) behind = c;
      return behind == null;
    });
    if (behind == null) continue;
    (e.widget as RichText).text.visitChildren((s) {
      final c = s.style?.color, text = s is TextSpan ? s.text ?? '' : '';
      // Material draws the arrow of a disabled dropdown in this solid grey.
      if (c == Colors.grey.shade400) return true;
      if (c == null || c.a < 0.99 || text.trim().isEmpty) return true;
      final icon = s.style?.fontFamily == 'MaterialIcons', r = contrast(c, behind!);
      if (r < (icon ? 3 : 4.5)) problems.add('"${icon ? 'icon ${text.runes.first.toRadixString(16)}' : text}" ${r.toStringAsFixed(2)}');
      return true;
    });
  }
  return problems.toList();
}
