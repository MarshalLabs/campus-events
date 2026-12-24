import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'core/config/env.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  assert(Env.supabaseKey != '', 'Run with --dart-define-from-file=env/local.env');
  await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabaseKey);
  final prefs = await SharedPreferences.getInstance();
  // Failed reads show a "Try again" button instead of retrying in the background.
  runApp(ProviderScope(retry: (_, _) => null, overrides: overrides(Supabase.instance.client, prefs), child: const CampusEventsApp()));
}
