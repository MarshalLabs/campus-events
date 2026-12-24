import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/place.dart';
import '../domain/route.dart';

final placesRepositoryProvider = Provider<PlacesRepository>((_) => throw UnimplementedError());
final mapsLauncherProvider = Provider<MapsLauncher>((_) => throw UnimplementedError());
final placesProvider = FutureProvider.autoDispose<List<Place>>((ref) => ref.watch(placesRepositoryProvider).places());

/// Routes to a hall, or to its building when none are written for the hall itself.
final routesProvider = FutureProvider.autoDispose.family<WalkRoutes, (String, String?)>((ref, ids) async {
  final repo = ref.watch(placesRepositoryProvider), own = await repo.routes(ids.$1);
  return own.isEmpty && ids.$2 != null ? WalkRoutes((await repo.routes(ids.$2!)).all, toBuilding: true) : own;
});

/// The map picture under the pins. Tests replace it, so they never use the network.
final mapTilesProvider = Provider<Widget Function()>((_) => throw UnimplementedError());
