import 'package:campus_events/core/art/art.dart';
import 'package:campus_events/core/art/icons.dart';
import 'package:campus_events/core/art/vector.dart';
import 'package:campus_events/features/events/domain/event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A drawing with a mistake in it breaks the whole screen it is on.
void main() {
  testWidgets('every picture, scene and icon can be drawn', (t) async {
    t.view.physicalSize = const Size(2000, 9000);
    addTearDown(t.view.reset);
    await t.pumpWidget(Directionality(
      textDirection: TextDirection.rtl,
      child: Theme(
        data: ThemeData(),
        child: Wrap(children: [
          for (final type in EventType.values) ...[EventArt(type), SizedBox(width: 390, height: 330, child: EventScene(type))],
          for (final kind in PlaceKind.values) PlaceArt(kind, width: 322, height: 396),
          for (final icon in GateIcon.values) LineIcon(icon, color: const Color(0xFF000000)),
        ]),
      ),
    ));
    expect(t.takeException(), isNull);
  });

  test('a path command that is not supported is an error, not a wrong picture', () => expect(() => vectorPath('M0 0q1 1 2 2'), throwsFormatException));
}
