import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/absence.dart';

final absenceRepositoryProvider = Provider<AbsenceRepository>((_) => throw UnimplementedError());
final absenceFormsProvider = FutureProvider.autoDispose.family<List<AbsenceForm>, String>((ref, id) => ref.watch(absenceRepositoryProvider).forEvent(id));
