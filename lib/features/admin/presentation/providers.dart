import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../events/domain/event.dart';
import '../domain/admin.dart';

final adminRepositoryProvider = Provider<AdminRepository>((_) => throw UnimplementedError());
final waitingEventsProvider = FutureProvider.autoDispose<List<Event>>((ref) => ref.watch(adminRepositoryProvider).waiting());
final leadersProvider = FutureProvider.autoDispose.family<List<Leader>, String>((ref, id) => ref.watch(adminRepositoryProvider).leaders(id));
final facultyAdminsProvider = FutureProvider.autoDispose<List<FacultyAdmin>>((ref) => ref.watch(adminRepositoryProvider).admins());
final staffProvider = FutureProvider.autoDispose<List<String>>((ref) => ref.watch(adminRepositoryProvider).staff());
