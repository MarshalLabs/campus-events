import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import '../../../core/config/env.dart';
import '../domain/notifications.dart';

/// Stand-in for push: shows a phone notification for each inbox item that
/// arrives while the app is running. It cannot wake a closed app.
class LocalPush implements PushGateway {
  LocalPush(this._inbox);
  final NotificationsRepository _inbox;
  final _plugin = FlutterLocalNotificationsPlugin();
  StreamSubscription<AppNotification>? _sub;

  static const _details = NotificationDetails(
      android: AndroidNotificationDetails('campus', 'Campus Events', importance: Importance.high, priority: Priority.high));

  @override
  Future<bool> askPermission() async =>
      await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission() ?? true;

  @override
  Future<void> start({required void Function(String route) onOpen}) async {
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: (r) => r.payload == null ? null : onOpen(r.payload!),
    );
    // Firebase shows messages in this channel while the app is closed, so it must exist beforehand.
    await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel('campus', 'Campus Events', importance: Importance.high));
    await _sub?.cancel();
    _sub = _inbox.arrivals().listen((n) => show(n.id.hashCode, n.title, n.body, routeFor(n.targetType, n.targetId)));
  }

  Future<void> show(int id, String? title, String? body, String route) =>
      _plugin.show(id: id & 0x7fffffff, title: title, body: body, notificationDetails: _details, payload: route);

  @override
  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }
}

/// Firebase Cloud Messaging. Used when the FCM build settings are present.
/// NOT TESTED: it needs a Firebase project (docs/PROGRESS.md, "Needs founder").
class FirebasePush implements PushGateway {
  FirebasePush(this._db, this._local);
  final SupabaseClient _db;
  final LocalPush _local;
  String? _id;
  final _subs = <StreamSubscription<dynamic>>[];

  Future<void> _init() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: const FirebaseOptions(apiKey: Env.fcmApiKey, appId: Env.fcmAppId, messagingSenderId: Env.fcmSenderId, projectId: Env.fcmProjectId));
    }
  }

  @override
  Future<bool> askPermission() async {
    await _init();
    return (await FirebaseMessaging.instance.requestPermission()).authorizationStatus == AuthorizationStatus.authorized;
  }

  @override
  Future<void> start({required void Function(String route) onOpen}) async {
    await _init();
    await _local.start(onOpen: onOpen); // Shows items that arrive while the app is open.
    void open(RemoteMessage m) => onOpen(routeFor(m.data['target_type'] ?? '', m.data['target_id'] ?? ''));
    Future<void> save(String id) {
      _id = id;
      return _db.rpc('register_device', params: {'p_token': id, 'p_platform': 'android'});
    }

    final fm = FirebaseMessaging.instance;
    _subs.addAll([fm.onRegistered.listen(save), FirebaseMessaging.onMessageOpenedApp.listen(open)]);
    await fm.register();
    final first = await fm.getInitialMessage();
    if (first != null) open(first);
  }

  @override
  Future<void> stop() async {
    await _local.stop();
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    // Without this, the next person on this phone would get this person's notifications.
    if (_id != null) await _db.rpc('unregister_device', params: {'p_token': _id});
    if (Firebase.apps.isNotEmpty) await FirebaseMessaging.instance.unregister();
  }
}
