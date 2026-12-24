import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const url = 'http://127.0.0.1:54321';
const key = 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH';
const mail = 'http://127.0.0.1:54324';

/// Runs SQL as the database owner, to prepare or inspect data.
Future<String> sql(String q) async {
  final r = await Process.run('psql', ['-X', '-q', '-At', '-v', 'ON_ERROR_STOP=1', 'postgresql://postgres:postgres@127.0.0.1:54322/postgres', '-c', q]);
  if (r.exitCode != 0) throw StateError('${r.stderr}');
  return (r.stdout as String).trim();
}

SupabaseClient client() => SupabaseClient(url, key, authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit));

/// Reads the newest code from the local mailbox, as a person would.
Future<String> codeFor(String email) async {
  for (var i = 0; i < 40; i++) {
    final list = jsonDecode((await http.get(Uri.parse('$mail/api/v1/search?query=${Uri.encodeComponent('to:"$email"')}&limit=1'))).body)['messages'] as List;
    if (list.isNotEmpty) {
      final body = jsonDecode((await http.get(Uri.parse('$mail/api/v1/message/${list.first['ID']}'))).body)['HTML'] as String;
      final code = RegExp(r'\b\d{6}\b').firstMatch(body.replaceAll(RegExp(r'#[0-9A-Fa-f]{6}'), ''))?[0];
      if (code != null) return code;
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  throw StateError('No code arrived for $email');
}

Future<SupabaseClient> signIn(String email) async {
  final c = client();
  await http.delete(Uri.parse('$mail/api/v1/search?query=${Uri.encodeComponent('to:"$email"')}'));
  await c.auth.signInWithOtp(email: email);
  await c.auth.verifyOTP(email: email, token: await codeFor(email), type: OtpType.email);
  return c;
}

final _random = Random();

/// A new fake student for this run. Numbers start with 99, which the seed never uses.
class TestStudent {
  TestStudent._(this.number, this.db);
  final String number;
  final SupabaseClient db;
  String get id => db.auth.currentUser!.id;
  static Future<TestStudent> create({int faculty = 6}) async {
    final n = '99${_random.nextInt(1 << 30).toString().padLeft(10, '0')}';
    final db = await signIn('$n@students.asu.edu.jo');
    await db.from('profiles').update({'full_name': 'طالب اختبار $n', 'faculty_id': 'f0000000-0000-4000-8000-${'$faculty'.padLeft(12, '0')}'}).eq('id', db.auth.currentUser!.id);
    return TestStudent._(n, db);
  }

  Future<void> delete() async {
    await sql("delete from auth.users where id = '$id'");
    await db.dispose();
  }
}

/// A published event of the seed Software Engineering club. Returns its id.
Future<String> createEvent({String starts = "now() - interval '10 minutes'", String ends = "now() + interval '2 hours'", String extra = '', String values = ''}) => sql(
    "insert into events (club_id, faculty_id, location_id, title_ar, title_en, type, status, starts_at, ends_at, points, published_at$extra) "
    "values ('c0000000-0000-4000-8000-000000000001','f0000000-0000-4000-8000-000000000006','10000000-0000-4000-8000-000000000001','فعالية اختبار','API test event','workshop','published',$starts,$ends,5,now()$values) returning id");

Future<void> removeEvent(String id) => sql("begin; delete from auth.users where id in (select user_id from attendance where event_id='$id') and email like '99%'; delete from notifications where target_id='$id'; delete from events where id='$id'; commit;");

Future<SharedPreferences> prefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

/// Waits for a live update, up to 12 seconds. The test then checks the value itself.
Future<void> until(bool Function() ready) async {
  for (var i = 0; i < 120 && !ready(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}
