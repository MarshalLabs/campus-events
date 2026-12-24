import 'dart:async';

import 'package:flutter/widgets.dart' show Brightness;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cache/json_cache.dart';

/// Set at start-up in app/di.dart.
final prefsProvider = Provider<SharedPreferences>((_) => throw UnimplementedError());
final cacheProvider = Provider<JsonCache>((ref) => JsonCache(ref.watch(prefsProvider), () => null));
final offlineProvider = StreamProvider<bool>((ref) => ref.watch(cacheProvider).offline);

/// The current time, refreshed every 30 seconds so buttons change when check-in
/// opens or an event ends. Tests replace it with a fixed time.
class Clock extends Notifier<DateTime> {
  @override
  DateTime build() {
    final t = Timer.periodic(const Duration(seconds: 30), (_) => state = DateTime.now());
    ref.onDispose(t.cancel);
    return DateTime.now();
  }
}

final clockProvider = NotifierProvider<Clock, DateTime>(Clock.new);

/// Arabic until the person chooses otherwise.
class LocaleSetting extends Notifier<String> {
  @override
  String build() => ref.watch(prefsProvider).getString('locale') ?? 'ar';
  Future<void> set(String lang) async {
    state = lang;
    await ref.read(prefsProvider).setString('locale', lang);
  }
}

final localeProvider = NotifierProvider<LocaleSetting, String>(LocaleSetting.new);

/// Light, dark, or null to follow the phone.
class ThemeSetting extends Notifier<Brightness?> {
  @override
  Brightness? build() => switch (ref.watch(prefsProvider).getString('theme')) { 'light' => Brightness.light, 'dark' => Brightness.dark, _ => null };
  Future<void> set(Brightness? b) async {
    state = b;
    final p = ref.read(prefsProvider);
    b == null ? await p.remove('theme') : await p.setString('theme', b.name);
  }
}

final themeProvider = NotifierProvider<ThemeSetting, Brightness?>(ThemeSetting.new);
