class AbsenceForm {
  const AbsenceForm({this.id, required this.courseName, required this.courseNumber, required this.doctorName, this.submittedAt});
  final String? id;
  final String courseName, courseNumber, doctorName;
  final DateTime? submittedAt;
  bool get isSubmitted => submittedAt != null;
}

abstract interface class AbsenceRepository {
  Future<List<AbsenceForm>> forEvent(String eventId);
  Future<void> save(String eventId, AbsenceForm form);
  Future<void> setSubmitted(String formId, bool submitted);
  Future<void> delete(String formId);
}
