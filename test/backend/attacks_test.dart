@Tags(['backend'])
library;

import 'dart:convert';

import 'package:campus_events/core/error/failure.dart';
import 'package:campus_events/core/error/guard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support.dart';

/// Talks to the API directly, the way someone without the app would.
void main() {
  Future<http.Response> post(String path, Map<String, dynamic> body, {String? token}) => http.post(Uri.parse('$url$path'),
      headers: {'apikey': key, 'Content-Type': 'application/json', if (token != null) 'Authorization': 'Bearer $token'}, body: jsonEncode(body));

  test('addresses outside the university cannot create an account', () async {
    for (final email in ['someone@gmail.com', '1@asu.edu.jo', '1@students.asu.edu.jo.evil.com', 'ahmad@students.asu.edu.jo', '1+a@students.asu.edu.jo', 'stranger@staff.example']) {
      final otp = await post('/auth/v1/otp', {'email': email, 'create_user': true});
      expect(otp.statusCode, 403, reason: 'code for $email: ${otp.body}');
      final signup = await post('/auth/v1/signup', {'email': email, 'password': 'long-password-1'});
      expect(signup.statusCode, isNot(200), reason: 'password sign-up for $email');
      expect(await sql("select count(*) from auth.users where email = '$email'"), '0');
    }
    try {
      await guard(() => client().auth.signInWithOtp(email: 'someone@gmail.com'));
      fail('should be refused');
    } on Failure catch (f) {
      expect(f.kind, FailureKind.emailNotAllowed);
    }
  });

  test('a password cannot be planted on another student', () async {
    const email = '9900000000077@students.asu.edu.jo';
    addTearDown(() => sql("delete from auth.users where email = '$email'"));
    await post('/auth/v1/signup', {'email': email, 'password': 'attacker-pass-1'});
    await Future<void>.delayed(const Duration(milliseconds: 1200)); // one email per second per address
    final owner = await signIn(email); // the real owner signs in later with a code
    final attack = await post('/auth/v1/token?grant_type=password', {'email': email, 'password': 'attacker-pass-1'});
    expect(attack.statusCode, 400);
    // Even the owner cannot add one.
    await owner.auth.updateUser(UserAttributes(password: 'my-pass-12345')).then((_) {}, onError: (_) {});
    expect((await post('/auth/v1/token?grant_type=password', {'email': email, 'password': 'my-pass-12345'})).statusCode, 400);
    await owner.dispose();
  });

  test('wrong code is explained', () async {
    final s = await TestStudent.create();
    addTearDown(s.delete);
    try {
      await guard(() => client().auth.verifyOTP(email: '${s.number}@students.asu.edu.jo', token: '000000', type: OtpType.email));
      fail('should be refused');
    } on Failure catch (f) {
      expect(f.kind, FailureKind.codeWrong);
    }
  });

  test('email and university number are fixed', () async {
    final s = await TestStudent.create();
    addTearDown(s.delete);
    await s.db.auth.updateUser(UserAttributes(email: '9900000000088@students.asu.edu.jo')).then((_) {}, onError: (_) {});
    expect(await sql("select email || coalesce(email_change, '') from auth.users where id = '${s.id}'"), '${s.number}@students.asu.edu.jo');
    await expectLater(s.db.from('profiles').update({'student_number': '1'}).eq('id', s.id), throwsA(isA<PostgrestException>()));
  });

  test('visitors read nothing', () async {
    for (final t in ['profiles', 'events', 'registrations', 'attendance', 'staff_allowlist', 'notifications']) {
      final r = await http.get(Uri.parse('$url/rest/v1/$t?select=*'), headers: {'apikey': key});
      expect(r.statusCode, anyOf(401, 403), reason: '$t: ${r.body}');
    }
    expect((await post('/rest/v1/rpc/claim_push_batch', {})).statusCode, anyOf(401, 403, 404));
  });

  test('last seat: 8 students at the same moment, 1 seat', () async {
    final event = await createEvent(starts: "now() + interval '2 days'", ends: "now() + interval '2 days 1 hour'", extra: ', capacity', values: ', 1');
    final students = await Future.wait([for (var i = 0; i < 8; i++) TestStudent.create()]);
    addTearDown(() async {
      await removeEvent(event);
      for (final s in students) {
        await s.delete();
      }
    });
    final results = await Future.wait([for (final s in students) s.db.rpc('register_for_event', params: {'p_event': event})]);
    expect(results.where((r) => r == 'registered').length, 1);
    expect(results.where((r) => r == 'waitlisted').length, 7);
  });

  test('double scan at the same moment gives points once', () async {
    final s = await TestStudent.create();
    final event = await createEvent(extra: ', allows_walk_ins', values: ', true');
    addTearDown(() async {
      await s.delete();
      await removeEvent(event);
    });
    final token = await sql("select private.make_token('$event', now() + interval '40 seconds')");
    final tries = await Future.wait([for (var i = 0; i < 5; i++) s.db.rpc('check_in', params: {'p_token': token}).then<Object?>((v) => v, onError: (Object e) => null)]);
    expect(tries.nonNulls.length, 1);
    expect(await sql("select sum(amount) from points_ledger where user_id = '${s.id}'"), '5');
  });

  test('files: a student cannot upload to a channel or a club', () async {
    final s = await TestStudent.create();
    addTearDown(s.delete);
    final bytes = utf8.encode('x');
    await expectLater(s.db.storage.from('channel-files').uploadBinary('e0000000-0000-4000-8000-000000000001/a.pdf', bytes, fileOptions: const FileOptions(contentType: 'application/pdf')), throwsA(isA<StorageException>()));
    await expectLater(s.db.storage.from('public-media').uploadBinary('c0000000-0000-4000-8000-000000000001/a.png', bytes, fileOptions: const FileOptions(contentType: 'image/png')), throwsA(isA<StorageException>()));
  });
}
