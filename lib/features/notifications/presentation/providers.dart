import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/providers.dart';
import '../domain/notifications.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((_) => throw UnimplementedError());
final pushProvider = Provider<PushGateway>((_) => throw UnimplementedError());
/// Before signing out. A failure here must never keep someone signed in.
Future<void> stopPush(WidgetRef ref) async {
  try {
    await ref.read(pushProvider).stop().timeout(const Duration(seconds: 5));
  } catch (_) {}
}

final inboxProvider = StreamProvider<List<AppNotification>>((ref) {
  final id = ref.watch(userIdProvider).value;
  return id == null ? Stream.value(const []) : ref.watch(notificationsRepositoryProvider).watch();
});
final unreadInboxProvider = Provider<int>((ref) => (ref.watch(inboxProvider).value ?? const []).where((n) => !n.isRead).length);
final notificationSettingsProvider = FutureProvider.autoDispose<NotificationSettings>((ref) => ref.watch(notificationsRepositoryProvider).settings());
