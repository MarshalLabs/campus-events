import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/json_cache.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../domain/auth.dart';

Faculty facultyFrom(Map<String, dynamic> j) => Faculty(id: j['id'], nameAr: j['name_ar'], nameEn: j['name_en']);

Profile profileFrom(Map<String, dynamic> j) {
  final roles = (j['user_roles'] as List? ?? []).cast<Map<String, dynamic>>();
  return Profile(
    id: j['id'], studentNumber: j['student_number'], fullName: j['full_name'], facultyId: j['faculty_id'], locale: j['locale'],
    interests: (j['interests'] as List? ?? []).cast<String>(),
    clubs: [for (final m in (j['club_members'] as List? ?? [])) ClubRole(clubId: m['club_id'], role: m['role'])],
    isSuperAdmin: roles.any((r) => r['role'] == 'super_admin'),
    adminFacultyIds: [for (final r in roles) if (r['role'] == 'faculty_admin') r['faculty_id'] as String],
  );
}

class SupabaseAuth implements AuthRepository {
  SupabaseAuth(this._db, this._cache);
  final SupabaseClient _db;
  final JsonCache _cache;

  @override
  String? get userId => _db.auth.currentUser?.id;

  @override
  Stream<String?> watchUserId() => _db.auth.onAuthStateChange.map((s) => s.session?.user.id).distinct();

  @override
  Future<void> sendCode(String email) => guard(() => _db.auth.signInWithOtp(email: email.trim().toLowerCase()));

  @override
  Future<void> verifyCode(String email, String code) =>
      guard(() => _db.auth.verifyOTP(email: email.trim().toLowerCase(), token: normalizeDigits(code.trim()), type: OtpType.email));

  @override
  Future<Profile> profile() async {
    final id = userId;
    if (id == null) throw const Failure(FailureKind.signedOut);
    // Club members and roles are also visible to admins for other people, so filter to this user.
    return profileFrom(await _cache.through('profile', () => _db.from('profiles')
        .select('*, club_members!club_members_user_id_fkey(club_id, role), user_roles!user_roles_user_id_fkey(role, faculty_id)').eq('id', id).single()));
  }

  @override
  Future<List<Faculty>> faculties() async =>
      [for (final j in await _cache.through('faculties', () => _db.from('faculties').select().order('name_ar'))) facultyFrom(j)];

  @override
  Future<void> saveProfile({String? fullName, String? facultyId, String? locale, List<String>? interests}) => guard(() => _db.from('profiles').update({
        'full_name': ?fullName?.trim(), 'faculty_id': ?facultyId, 'locale': ?locale, 'interests': ?interests,
      }).eq('id', userId!));

  @override
  Future<void> signOut() async {
    // The local session must end even without a connection.
    try {
      await _db.auth.signOut();
    } catch (_) {
      await _db.auth.signOut(scope: SignOutScope.local);
    }
    await _cache.clear();
  }

  @override
  Future<void> deleteAccount() async {
    await guard(() => _db.rpc('delete_account'));
    await _db.auth.signOut(scope: SignOutScope.local).catchError((_) {});
    await _cache.clear();
  }
}
