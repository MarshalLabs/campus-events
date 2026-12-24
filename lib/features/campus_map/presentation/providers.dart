import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/place.dart';

final placesRepositoryProvider = Provider<PlacesRepository>((_) => throw UnimplementedError());
final mapsLauncherProvider = Provider<MapsLauncher>((_) => throw UnimplementedError());
final placesProvider = FutureProvider.autoDispose<List<Place>>((ref) => ref.watch(placesRepositoryProvider).places());

/// The map picture under the pins. Tests replace it, so they never use the network.
final mapTilesProvider = Provider<Widget Function()>((_) => throw UnimplementedError());
