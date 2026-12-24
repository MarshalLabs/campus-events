import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../auth/domain/auth.dart';
import '../../events/data/supabase_events.dart';
import '../../events/domain/event.dart';
import '../domain/admin.dart';

class SupabaseAdmin implements AdminRepository {
  SupabaseAdmin(this._db);
  final SupabaseClient _db;

  Future<void> _call(String fn, Map<String, dynamic> p) => guard(() => _db.rpc(fn, params: p));

  /// RLS hides rows instead of failing, so "nothing changed" means "not allowed".
  Future<void> _changed(Future<List<dynamic>> Function() q) => guard(() async {
        if ((await q()).isEmpty) throw const Failure(FailureKind.notAllowed);
      });

  @override
  Future<List<Event>> waiting() async =>
      [for (final j in await guard(() => _db.from('events').select(eventFields).eq('status', 'pending').order('starts_at'))) eventFrom(j)];
  @override
  Future<void> approve(String id, {required int points, required bool excusesAbsence}) =>
      _call('review_event', {'p_event': id, 'p_approve': true, 'p_points': points, 'p_excuses_absence': excusesAbsence});
  @override
  Future<void> reject(String id, String reason) => _call('review_event', {'p_event': id, 'p_approve': false, 'p_reason': reason});
  @override
  Future<void> setPoints(String id, {required int points, required bool excusesAbsence}) =>
      _call('set_event_points', {'p_event': id, 'p_points': points, 'p_excuses_absence': excusesAbsence});
  @override
  Future<void> reversePoints(String attendanceId, String reason) => _call('reverse_points', {'p_attendance': attendanceId, 'p_reason': reason});

  @override
  Future<void> saveClub({String? id, required String nameAr, required String nameEn, String? facultyId, bool isActive = true}) {
    final row = {'name_ar': nameAr.trim(), 'name_en': nameEn.trim(), 'faculty_id': facultyId};
    return _changed(() => id == null ? _db.from('clubs').insert(row).select('id') : _db.from('clubs').update({...row, 'is_active': isActive}).eq('id', id).select('id'));
  }

  @override
  Future<List<Leader>> leaders(String clubId) async => [
        for (final j in await guard<dynamic>(() => _db.rpc('club_leaders', params: {'p_club': clubId}))) Leader(role: j['role'], name: j['full_name'] ?? '', studentNumber: j['student_number'] ?? '')
      ];
  @override
  Future<void> setLeader(String clubId, String role, String number) => _call('set_club_leader', {'p_club': clubId, 'p_role': role, 'p_student_number': normalizeDigits(number.trim())});
  @override
  Future<void> removeLeader(String clubId, String role) => _call('remove_club_leader', {'p_club': clubId, 'p_role': role});

  @override
  Future<void> saveFaculty({String? id, required String nameAr, required String nameEn}) {
    final row = {'name_ar': nameAr.trim(), 'name_en': nameEn.trim()};
    return _changed(() => id == null ? _db.from('faculties').insert(row).select('id') : _db.from('faculties').update(row).eq('id', id).select('id'));
  }

  @override
  Future<void> deleteFaculty(String id) => _changed(() => _db.from('faculties').delete().eq('id', id).select('id'));
  @override
  Future<List<FacultyAdmin>> admins() async => [
        for (final j in await guard<dynamic>(() => _db.rpc('list_faculty_admins'))) FacultyAdmin(roleId: j['role_id'], facultyId: j['faculty_id'], email: j['email'], name: j['full_name'])
      ];
  @override
  Future<void> addAdmin(String login, Faculty f) => _call('grant_faculty_admin', {'p_login': login.trim(), 'p_faculty': f.id});
  @override
  Future<void> removeAdmin(String roleId) => _call('revoke_faculty_admin', {'p_role_id': roleId});
  @override
  Future<List<String>> staff() async => [for (final j in await guard(() => _db.from('staff_allowlist').select('email').order('email'))) j['email'] as String];
  @override
  Future<void> addStaff(String email) => guard(() => _db.from('staff_allowlist').insert({'email': email.trim().toLowerCase()}));
  @override
  Future<void> removeStaff(String email) => _call('remove_staff', {'p_email': email});
}
