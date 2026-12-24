class Faculty {
  const Faculty({required this.id, required this.nameAr, required this.nameEn});
  final String id, nameAr, nameEn;
  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
}

/// Where a person holds the president or deputy role.
class ClubRole {
  const ClubRole({required this.clubId, required this.role});
  final String clubId, role;
}

class Profile {
  const Profile({required this.id, this.studentNumber, this.fullName, this.facultyId, this.locale = 'ar', this.interests = const [],
    this.clubs = const [], this.isSuperAdmin = false, this.adminFacultyIds = const []});
  final String id;
  final String? studentNumber, fullName, facultyId;
  final String locale;
  final List<String> interests;
  final List<ClubRole> clubs;
  final bool isSuperAdmin;
  final List<String> adminFacultyIds;

  bool get isStudent => studentNumber != null;
  bool get isOrganizer => clubs.isNotEmpty;
  bool get isAdmin => isSuperAdmin || adminFacultyIds.isNotEmpty;

  /// Staff have no faculty of their own to choose.
  bool get isComplete => fullName != null && (facultyId != null || !isStudent);
  bool leads(String clubId) => clubs.any((c) => c.clubId == clubId);

  /// Mirrors can_manage_club() for showing buttons. The server decides.
  bool canManage(String? clubFacultyId) => isSuperAdmin || (clubFacultyId != null && adminFacultyIds.contains(clubFacultyId));
}

abstract interface class AuthRepository {
  /// Emits the user id, or null when signed out.
  Stream<String?> watchUserId();
  String? get userId;
  Future<void> sendCode(String email);
  Future<void> verifyCode(String email, String code);
  Future<Profile> profile();
  Future<List<Faculty>> faculties();
  Future<void> saveProfile({String? fullName, String? facultyId, String? locale, List<String>? interests});
  Future<void> signOut();
  Future<void> deleteAccount();
}

final _digits = RegExp(r'^[0-9]{1,20}$');

/// The full address for a typed university number, or null if it isn't digits.
/// Arabic digits are accepted, because Arabic keyboards type them.
String? studentEmail(String typed, String domain) {
  final n = normalizeDigits(typed.trim());
  return _digits.hasMatch(n) ? '$n@$domain' : null;
}

String normalizeDigits(String s) => s.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (m) {
  final c = m[0]!.codeUnitAt(0);
  return '${c >= 0x6F0 ? c - 0x6F0 : c - 0x660}';
});

bool looksLikeEmail(String s) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s.trim());
