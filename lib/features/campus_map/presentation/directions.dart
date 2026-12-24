import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/ui.dart';
import 'providers.dart';

/// Opens the phone's maps app with walking directions, or says why it can't.
Future<void> openDirections(BuildContext context, WidgetRef ref, ({double lat, double lng})? point) async {
  if (point == null) return context.say(context.l.noPlaceYet);
  final ok = await ref.read(mapsLauncherProvider).walkTo(point.lat, point.lng);
  if (ok || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(c.l.noMapsApp), content: Text(c.l.noMapsAppBody(ltr('${point.lat.toStringAsFixed(5)}, ${point.lng.toStringAsFixed(5)}'))),
      actions: [
        TextButton(onPressed: () => copyText(context, '${point.lat}, ${point.lng}'), child: Text(c.l.copyLocation)),
        FilledButton(onPressed: () => Navigator.pop(c), child: Text(c.l.done)),
      ],
    ),
  );
}
