import '../../auth/domain/auth.dart';
import '../../events/domain/event.dart';

class Leader {
  const Leader({required this.role, required this.name, required this.studentNumber});
  final String role, name, studentNumber;
}

class FacultyAdmin {
  const FacultyAdmin({required this.roleId, required this.facultyId, required this.email, this.name});
  final String roleId, facultyId, email;
  final String? name;
}

abstract interface class AdminRepository {
  Future<List<Event>> waiting();
  Future<void> approve(String eventId, {required int points, required bool excusesAbsence});
  Future<void> reject(String eventId, String reason);
  Future<void> setPoints(String eventId, {required int points, required bool excusesAbsence});
  Future<void> reversePoints(String attendanceId, String reason);

  Future<void> saveClub({String? id, required String nameAr, required String nameEn, String? facultyId, bool isActive = true});
  Future<List<Leader>> leaders(String clubId);
  Future<void> setLeader(String clubId, String role, String studentNumber);
  Future<void> removeLeader(String clubId, String role);

  // Super admin
  Future<void> saveFaculty({String? id, required String nameAr, required String nameEn});
  Future<void> deleteFaculty(String id);
  Future<List<FacultyAdmin>> admins();
  Future<void> addAdmin(String login, Faculty faculty);
  Future<void> removeAdmin(String roleId);
  Future<List<String>> staff();
  Future<void> addStaff(String email);
  Future<void> removeStaff(String email);
}
