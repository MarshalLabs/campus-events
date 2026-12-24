import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/json_cache.dart';
import '../../../core/error/guard.dart';
import '../domain/notifications.dart';

AppNotification notificationFrom(Map<String, dynamic> j) => AppNotification(id: j['id'], type: j['type'], title: j['title'], body: j['body'],
    targetType: j['target_type'], targetId: j['target_id'], createdAt: DateTime.parse(j['created_at']), isRead: j['read_at'] != null);

class SupabaseNotifications implements NotificationsRepository {
  SupabaseNotifications(this._db, this._cache);
  final SupabaseClient _db;
  final JsonCache _cache;
  String get _me => _db.auth.currentUser?.id ?? '';

  /// Null means "connected": time to reload, because something may have been missed.
  Stream<PostgresChangePayload?> _changes() {
    late final StreamController<PostgresChangePayload?> out;
    RealtimeChannel? live;
    out = StreamController(
      onListen: () => live = _db.channel('inbox:$_me:${DateTime.now().microsecondsSinceEpoch}').onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'notifications',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'user_id', value: _me), callback: out.add)
        ..subscribe((status, _) {
          if (status == RealtimeSubscribeStatus.subscribed && !out.isClosed) out.add(null);
        }),
      onCancel: () async {
        if (live != null) await _db.removeChannel(live!);
      },
    );
    return out.stream;
  }

  Future<List<AppNotification>> _load() async => [
        for (final j in await _cache.through('inbox', () => _db.from('notifications').select().eq('user_id', _me).order('created_at', ascending: false).limit(100))) notificationFrom(j)
      ];

  @override
  Stream<List<AppNotification>> watch() async* {
    // yield* passes an error on and keeps listening, so one bad reload never stops the inbox.
    yield* Stream.fromFuture(_load());
    await for (final _ in _changes()) {
      yield* Stream.fromFuture(_load());
    }
  }

  @override
  Stream<AppNotification> arrivals() => _changes().where((p) => p?.eventType == PostgresChangeEvent.insert).map((p) => notificationFrom(p!.newRecord));

  String get _now => DateTime.now().toUtc().toIso8601String();
  @override
  Future<void> markRead(String id) => guard(() => _db.from('notifications').update({'read_at': _now}).eq('id', id));
  @override
  Future<void> markAllRead() => guard(() => _db.from('notifications').update({'read_at': _now}).eq('user_id', _me).isFilter('read_at', null));

  @override
  Future<NotificationSettings> settings() async {
    final j = await guard(() => _db.from('notification_settings').select().eq('user_id', _me).single());
    return NotificationSettings(reminders: j['reminders_on'], channelMessages: j['channel_messages_on']);
  }

  @override
  Future<void> saveSettings(NotificationSettings s) =>
      guard(() => _db.from('notification_settings').update({'reminders_on': s.reminders, 'channel_messages_on': s.channelMessages}).eq('user_id', _me));
}
