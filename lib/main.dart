import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'core/cache/json_cache.dart';
import 'core/config/env.dart';
import 'features/auth/data/supabase_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  assert(Env.supabaseKey != '', 'Run with --dart-define-from-file=env/local.env');
  await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabaseKey);
  final prefs = await SharedPreferences.getInstance();
  final db = Supabase.instance.client;
  final cache = JsonCache(prefs, () => db.auth.currentUser?.id);
  runApp(PerUserApp(auth: SupabaseAuth(db, cache), overrides: overrides(db, prefs), onSignedOut: cache.clear));
}
