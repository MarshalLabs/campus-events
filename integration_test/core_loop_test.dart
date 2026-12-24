import 'dart:convert';
import 'dart:math';

import 'package:campus_events/app/app.dart';
import 'package:campus_events/app/di.dart';
import 'package:campus_events/core/cache/json_cache.dart';
import 'package:campus_events/core/config/env.dart';
import 'package:campus_events/features/auth/data/supabase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Discover > register > check in > activity saved, on a real Android system and
/// the local server. Needs a freshly seeded database:
///   supabase db reset && flutter test integration_test --dart-define-from-file=env/emulator.env
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final mail = Env.supabaseUrl.replaceFirst('54321', '54324');

  Future<String> code(String email) async {
    for (var i = 0; i < 60; i++) {
      final list = jsonDecode((await http.get(Uri.parse('$mail/api/v1/search?query=${Uri.encodeComponent('to:"$email"')}&limit=1'))).body)['messages'] as List;
      if (list.isNotEmpty) {
        final html = jsonDecode((await http.get(Uri.parse('$mail/api/v1/message/${list.first['ID']}'))).body)['HTML'] as String;
        final m = RegExp(r'\b\d{6}\b').firstMatch(html.replaceAll(RegExp('#[0-9A-Fa-f]{6}'), ''));
        if (m != null) return m[0]!;
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    throw StateError('No email for $email');
  }

  testWidgets('the core loop', (t) async {
    await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabaseKey);
    final db = Supabase.instance.client;
    await db.auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setString('locale', 'en');
    void Function(String)? camera;
    await t.pumpWidget(PerUserApp(
        auth: SupabaseAuth(db, JsonCache(prefs, () => db.auth.currentUser?.id)), onSignedOut: () {},
        overrides: overrides(db, prefs, scanner: (onCode) {
          camera = onCode;
          return const ColoredBox(color: Color(0xFF333333));
        })));

    Future<Finder> wait(Finder f) async {
      for (var i = 0; i < 100; i++) {
        await t.pump(const Duration(milliseconds: 100));
        if (f.evaluate().isNotEmpty) return f;
      }
      throw TestFailure('Never appeared: $f. On screen: ${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).nonNulls.take(25).join(' | ')}');
    }

    Future<void> tap(Finder f) async {
      await wait(f);
      await t.ensureVisible(f.first);
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(f.first);
      await t.pump(const Duration(milliseconds: 400));
    }

    // Sign in with the emailed code
    final number = '99${Random().nextInt(1 << 30)}', email = '$number@${Env.studentDomain}';
    await wait(find.byKey(const Key('login')));
    await t.enterText(find.byKey(const Key('login')), number);
    await tap(find.text('Send sign-in code'));
    await wait(find.byKey(const Key('code')));
    await t.enterText(find.byKey(const Key('code')), await code(email));
    await tap(find.text('Sign in'));

    // Onboarding
    await wait(find.byKey(const Key('name')));
    await t.enterText(find.byKey(const Key('name')), 'Device Test');
    await tap(find.byKey(const Key('faculty')));
    await tap(find.text('Faculty of Information Technology').last);
    await tap(find.text('Start'));
    await wait(find.text('Happening now'));

    // Register for an event that starts later
    final upcoming = (await db.from('events').select('id, title_en').eq('status', 'published').gt('starts_at', DateTime.now().toUtc().toIso8601String()).isFilter('registration_url', null).order('starts_at').limit(1)).single;
    await tap(find.byKey(const Key('search')));
    await wait(find.byType(TextField));
    await t.enterText(find.byType(TextField), upcoming['title_en'] as String);
    await t.pump(const Duration(seconds: 1));
    await tap(find.widgetWithText(InkWell, upcoming['title_en'] as String));
    await tap(find.byKey(const Key('main-action')));
    await wait(find.textContaining('You are '));
    await tap(find.text('Not now'));
    await tap(find.text('Done'));
    expect((await db.from('registrations').select().eq('event_id', upcoming['id'] as String)).length, 1);
    await tap(find.byTooltip('Back'));
    await tap(find.byTooltip('Back'));

    // The organizer's phone shows a code; this phone scans it
    final organizer = SupabaseClient(Env.supabaseUrl, Env.supabaseKey, authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit));
    const president = '900000021@${Env.studentDomain}';
    await http.delete(Uri.parse('$mail/api/v1/search?query=${Uri.encodeComponent('to:"$president"')}'));
    await organizer.auth.signInWithOtp(email: president);
    await organizer.auth.verifyOTP(email: president, token: await code(president), type: OtpType.email);
    const live = 'e0000000-0000-4000-8000-000000000001';
    final issued = await organizer.rpc('issue_check_in_token', params: {'p_event': live});
    final token = (issued is List ? issued.first : issued)['token'] as String;
    // Walk there step by step, then check in from the event
    final title = (await db.from('events').select('title_en').eq('id', live).single())['title_en'] as String;
    await tap(find.text(title));
    await tap(find.text('How do you get there?'));
    await tap(find.byKey(const Key('start-walking')));
    await tap(find.byKey(const Key('next-step')));
    await tap(find.byTooltip('Close the steps'));
    await tap(find.byTooltip('Back'));
    await tap(find.byKey(const Key('main-action')));
    await wait(find.textContaining('Point the camera'));
    camera!(token);
    await wait(find.text('You are checked in'));

    // The activity is saved, with its points
    await tap(find.byKey(const Key('to-activities')));
    await wait(find.text('Not handed in'));
    expect((await db.from('attendance').select().eq('event_id', live)).length, 1);
    await organizer.dispose();
    await db.rpc('delete_account'); // leaves nothing behind
  }, timeout: const Timeout(Duration(minutes: 3)));
}
