import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../error/failure.dart';
import '../error/guard.dart';

/// Keeps the last good answer of each read, so the main screens open offline.
class JsonCache {
  JsonCache(this._prefs);
  final SharedPreferences _prefs;
  static const _prefix = 'cache:';

  final _offline = StreamController<bool>.broadcast();

  /// True after a read had to fall back to saved data; false after the next good read.
  Stream<bool> get offline => _offline.stream;

  Future<dynamic> through(String key, Future<dynamic> Function() fetch) async {
    try {
      final fresh = await guard(fetch);
      _offline.add(false);
      unawaited(_prefs.setString('$_prefix$key', jsonEncode(fresh)));
      return fresh;
    } on Failure catch (f) {
      if (f.kind != FailureKind.offline) rethrow;
      _offline.add(true);
      final saved = _prefs.getString('$_prefix$key');
      if (saved == null) rethrow;
      return jsonDecode(saved);
    }
  }

  /// Called on sign-out, so the next person on this phone sees nothing.
  Future<void> clear() async {
    for (final k in _prefs.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
      await _prefs.remove(k);
    }
  }
}
