import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/check_in.dart';

final checkInRepositoryProvider = Provider<CheckInRepository>((_) => throw UnimplementedError());
final checkInCountProvider = StreamProvider.autoDispose.family<int, String>((ref, id) => ref.watch(checkInRepositoryProvider).watchCount(id));

/// The camera view. Tests replace it with one that "sees" a given code.
final scannerProvider = Provider<Widget Function(void Function(String code) onCode)>((_) => throw UnimplementedError());

/// The phone's position, or null when the person refuses. Used once and not stored.
final positionProvider = Provider<Future<({double lat, double lng})?> Function()>((_) => throw UnimplementedError());
