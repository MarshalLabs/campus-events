import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/providers.dart';
import '../../events/presentation/providers.dart';
import '../domain/registration.dart';

final registrationRepositoryProvider = Provider<RegistrationRepository>((_) => throw UnimplementedError());
final myEventsProvider = FutureProvider<List<MyEvent>>((ref) {
  ref.watch(userIdProvider);
  return ref.watch(registrationRepositoryProvider).mine();
});

/// After joining or leaving, seats and lists change together.
void refreshEvent(WidgetRef ref, String eventId) {
  ref.invalidate(eventProvider(eventId));
  ref.invalidate(upcomingEventsProvider);
  ref.invalidate(myEventsProvider);
}
