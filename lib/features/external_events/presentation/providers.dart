import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/providers.dart';
import '../domain/external_event.dart';

final externalRepositoryProvider = Provider<ExternalEventsRepository>((_) => throw UnimplementedError());
final externalSearchProvider = FutureProvider.autoDispose.family<List<ExternalEvent>, ExternalFilter>((ref, f) => ref.watch(externalRepositoryProvider).search(f));
final externalEventProvider = FutureProvider.autoDispose.family<ExternalEvent, String>((ref, id) => ref.watch(externalRepositoryProvider).byId(id));
final savedExternalProvider = FutureProvider<List<ExternalEvent>>((ref) {
  ref.watch(userIdProvider);
  return ref.watch(externalRepositoryProvider).saved();
});
final waitingExternalProvider = FutureProvider.autoDispose<List<ExternalEvent>>((ref) => ref.watch(externalRepositoryProvider).waiting());
final openReportsProvider = FutureProvider.autoDispose<List<ExternalReport>>((ref) => ref.watch(externalRepositoryProvider).openReports());
