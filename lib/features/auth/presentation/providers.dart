import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/auth.dart';

final authRepositoryProvider = Provider<AuthRepository>((_) => throw UnimplementedError());
final userIdProvider = StreamProvider<String?>((ref) => ref.watch(authRepositoryProvider).watchUserId());

/// The signed-in person. Every provider with personal data watches this, so
/// nothing from one person is left for the next.
final profileProvider = FutureProvider<Profile?>((ref) async {
  final id = await ref.watch(userIdProvider.future);
  return id == null ? null : ref.watch(authRepositoryProvider).profile();
});
final facultiesProvider = FutureProvider<List<Faculty>>((ref) {
  ref.watch(userIdProvider);
  return ref.watch(authRepositoryProvider).faculties();
});
