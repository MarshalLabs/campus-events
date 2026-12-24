import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/env.dart';
import '../../../core/theme/tokens.dart';

/// Asks for permission, then follows the phone. Null when refused. Nothing is sent or stored.
final livePositionProvider = Provider<Future<Stream<LatLng>?> Function()>((_) => throw UnimplementedError());

class MapCredit extends StatelessWidget {
  const MapCredit({super.key});
  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.bottomStart,
        child: Container(color: context.colors.surface, padding: const EdgeInsets.symmetric(horizontal: Space.xs), child: Text(Env.tileAttribution, textDirection: TextDirection.ltr, style: context.text.labelSmall)),
      );
}
