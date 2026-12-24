import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../events/domain/event.dart';
import '../../external_events/domain/external_event.dart';
import '../../external_events/presentation/providers.dart';
import '../domain/admin.dart';

final adminRepositoryProvider = Provider<AdminRepository>((_) => throw UnimplementedError());
final waitingEventsProvider = FutureProvider.autoDispose<List<Event>>((ref) => ref.watch(adminRepositoryProvider).waiting());
final leadersProvider = FutureProvider.autoDispose.family<List<Leader>, String>((ref, id) => ref.watch(adminRepositoryProvider).leaders(id));
final facultyAdminsProvider = FutureProvider.autoDispose<List<FacultyAdmin>>((ref) => ref.watch(adminRepositoryProvider).admins());
final staffProvider = FutureProvider.autoDispose<List<String>>((ref) => ref.watch(adminRepositoryProvider).staff());

/// One request waiting for an admin: a club event, an outside suggestion, or a report.
class Request {
  const Request.event(Event e) : event = e, external = null, report = null;
  const Request.external(ExternalEvent e) : external = e, event = null, report = null;
  const Request.report(ExternalReport r) : report = r, event = null, external = null;
  final Event? event;
  final ExternalEvent? external;
  final ExternalReport? report;
  String get id => event?.id ?? external?.id ?? report!.eventId;
  String get route => event != null ? '/admin/event/$id' : '/admin/external/$id';

  /// When it is too late to decide. Reports have no date, so they come first.
  DateTime? get due => event?.startsAt ?? external?.deadline;
}

/// Everything waiting, the most urgent first.
final requestsProvider = Provider.autoDispose<AsyncValue<List<Request>>>((ref) {
  final events = ref.watch(waitingEventsProvider), outside = ref.watch(waitingExternalProvider), reports = ref.watch(openReportsProvider);
  // All three together, so that a late one never moves the page under someone's finger.
  bool waits(AsyncValue<Object?> v) => !v.hasValue && !v.hasError;
  if (events.hasValue && (waits(outside) || waits(reports))) return const AsyncLoading();
  final seen = <String>{};
  return events.whenData((list) => [
        for (final r in reports.value ?? const <ExternalReport>[]) if (seen.add(r.eventId)) Request.report(r),
        ...[for (final e in list) Request.event(e), for (final e in outside.value ?? const <ExternalEvent>[]) Request.external(e)]..sort((a, b) => a.due!.compareTo(b.due!)),
      ]);
});
final waitingCountProvider = Provider.autoDispose<int>((ref) => ref.watch(requestsProvider).value?.length ?? 0);
