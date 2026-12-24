class AppNotification {
  const AppNotification({required this.id, required this.type, required this.title, required this.body, required this.targetType, required this.targetId, required this.createdAt, required this.isRead});
  final String id, type, title, body, targetType, targetId;
  final DateTime createdAt;
  final bool isRead;
}

class NotificationSettings {
  const NotificationSettings({this.reminders = true, this.channelMessages = true});
  final bool reminders, channelMessages;
}

/// The screen a notification is about.
String routeFor(String targetType, String id) => switch (targetType) {
      'event' => '/event/$id',
      'channel' => '/event/$id/channel',
      'absence' => '/event/$id/absence',
      'external_event' => '/external/$id',
      'review_event' => '/admin/event/$id',
      'review_external' => '/admin/external/$id',
      'organizer_event' => '/organizer/event/$id',
      _ => '/inbox',
    };

abstract interface class NotificationsRepository {
  /// Newest first. Updates live.
  Stream<List<AppNotification>> watch();

  /// Each notification that arrives while the app is open.
  Stream<AppNotification> arrivals();
  Future<void> markRead(String id);
  Future<void> markAllRead();
  Future<NotificationSettings> settings();
  Future<void> saveSettings(NotificationSettings s);
}

/// Delivery to the phone. Firebase in production, a local stand-in until then.
abstract interface class PushGateway {
  /// Asks the person. True when allowed.
  Future<bool> askPermission();
  Future<void> start({required void Function(String route) onOpen});
  Future<void> stop();
}
