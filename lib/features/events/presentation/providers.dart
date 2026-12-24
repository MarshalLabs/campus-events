import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/providers.dart';
import '../domain/event.dart';

final eventsRepositoryProvider = Provider<EventsRepository>((_) => throw UnimplementedError());
final upcomingEventsProvider = FutureProvider.autoDispose<List<Event>>((ref) {
  ref.watch(userIdProvider);
  return ref.watch(eventsRepositoryProvider).upcoming();
});
final eventProvider = FutureProvider.autoDispose.family<Event, String>((ref, id) => ref.watch(eventsRepositoryProvider).byId(id));
final searchProvider = FutureProvider.autoDispose.family<List<Event>, EventFilter>((ref, f) => ref.watch(eventsRepositoryProvider).search(f));
final clubsProvider = FutureProvider.autoDispose<List<Club>>((ref) => ref.watch(eventsRepositoryProvider).clubs());
