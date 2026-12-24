import 'dart:typed_data';

import '../../events/domain/event.dart';

class EventDraft {
  const EventDraft({required this.clubId, required this.titleAr, required this.titleEn, required this.descriptionAr, required this.descriptionEn,
    required this.type, required this.startsAt, required this.endsAt, this.facultyId, this.placeId, this.boothName, this.boothLat, this.boothLng, this.capacity,
    this.registrationUrl, this.allowsWalkIns = false, this.checkInRadius, this.coverUrl});
  final String clubId, titleAr, titleEn, descriptionAr, descriptionEn;
  final EventType type;
  final DateTime startsAt, endsAt;
  final String? facultyId, placeId, boothName, registrationUrl, coverUrl;
  final double? boothLat, boothLng;
  final int? capacity, checkInRadius;
  final bool allowsWalkIns;
  bool get hasBooth => boothName != null && boothLat != null && boothLng != null;
}

class Attendee {
  const Attendee({required this.userId, required this.name, required this.studentNumber, required this.status, this.attendanceId, this.checkedInAt, this.isManual = false, this.reason});
  final String userId, name, studentNumber, status;
  final String? attendanceId, reason;
  final DateTime? checkedInAt;
  final bool isManual;
}

abstract interface class OrganizerRepository {
  Future<List<Event>> clubEvents(String clubId);
  Future<String> saveEvent(EventDraft draft, {String? id});
  Future<void> submit(String eventId);
  Future<void> cancel(String eventId);
  Future<List<Attendee>> roster(String eventId);
  Future<void> saveClub(String clubId, {String? description, String? contact, String? logoUrl});
  /// A club logo or an event cover. Returns its address.
  Future<String> uploadImage(String clubId, Uint8List bytes, String mimeType, {String name = 'logo'});
}

/// CSV for spreadsheets. The first character tells Excel it is UTF-8, so Arabic opens correctly.
String attendanceCsv(List<Attendee> rows, {required List<String> header, required String Function(DateTime) time}) {
  String cell(String v) {
    // A value that starts like a formula would run when the file opens in Excel.
    final safe = RegExp(r'^[=+\-@\t\r]').hasMatch(v) ? "'$v" : v;
    return '"${safe.replaceAll('"', '""')}"';
  }

  return '\uFEFF${[
    header,
    for (final r in rows) [r.name, r.studentNumber, r.checkedInAt == null ? '' : time(r.checkedInAt!)],
  ].map((r) => r.map(cell).join(',')).join('\r\n')}\r\n';
}
