import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/providers.dart';
import '../domain/points.dart';

final pointsRepositoryProvider = Provider<PointsRepository>((_) => throw UnimplementedError());
final pointsSubmitterProvider = Provider<PointsSubmitter>((_) => throw UnimplementedError());
final activitiesProvider = FutureProvider<List<Activity>>((ref) {
  ref.watch(userIdProvider);
  return ref.watch(pointsRepositoryProvider).activities();
});
