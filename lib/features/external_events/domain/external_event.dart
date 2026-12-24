import '../../../core/format/dates.dart';

enum ExternalType { competition, hackathon, workshop, conference }

enum ExternalField { technology, engineering, business, design, science, health, humanities, law, other }

enum ExternalStatus { pending, published, rejected, removed }

class ExternalEvent {
  const ExternalEvent({required this.id, required this.titleAr, required this.titleEn, required this.type, required this.field, required this.organizer,
    required this.startsAt, required this.endsAt, required this.deadline, required this.officialUrl, required this.status, this.descriptionAr = '',
    this.descriptionEn = '', this.isOnline = false, this.city, this.place, this.lat, this.lng, this.fee = 0, this.eligibility, this.teamSize,
    this.clubId, this.createdBy, this.rejectionReason});
  final String id, titleAr, titleEn, descriptionAr, descriptionEn, organizer, officialUrl;
  final ExternalType type;
  final ExternalField field;
  final ExternalStatus status;
  final DateTime startsAt, endsAt, deadline;
  final bool isOnline;
  final String? city, place, eligibility, teamSize, clubId, createdBy, rejectionReason;
  final double? lat, lng;
  final double fee;

  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
  String description(String lang) => lang == 'ar' ? descriptionAr : descriptionEn;
  bool get isFree => fee == 0;
  bool registrationClosed(DateTime now) => !now.isBefore(deadline);
  bool hasEnded(DateTime now) => !now.isBefore(endsAt);

  /// Calendar days in Amman: 0 means it closes today. Check [registrationClosed] first.
  int daysLeft(DateTime now) => registrationClosed(now) ? 0 : Dates.dayStart(deadline).difference(Dates.dayStart(now)).inDays;

  /// The address shown before the browser opens.
  String get host => Uri.parse(officialUrl).host;
}

class ExternalFilter {
  const ExternalFilter({this.query = '', this.type, this.field, this.free, this.online});
  final String query;
  final ExternalType? type;
  final ExternalField? field;
  final bool? free, online;
  int get count => [type, field, free, online].nonNulls.length;
  @override
  bool operator ==(Object other) => other is ExternalFilter && other.query == query && other.type == type && other.field == field && other.free == free && other.online == online;
  @override
  int get hashCode => Object.hash(query, type, field, free, online);
}

/// What the add and suggest form sends.
class ExternalDraft {
  const ExternalDraft({required this.titleAr, required this.titleEn, required this.descriptionAr, required this.descriptionEn, required this.type,
    required this.field, required this.organizer, required this.startsAt, required this.endsAt, required this.deadline, required this.isOnline,
    required this.officialUrl, this.city, this.place, this.fee = 0, this.eligibility, this.teamSize, this.clubId});
  final String titleAr, titleEn, descriptionAr, descriptionEn, organizer, officialUrl;
  final ExternalType type;
  final ExternalField field;
  final DateTime startsAt, endsAt, deadline;
  final bool isOnline;
  final String? city, place, eligibility, teamSize;
  final double fee;

  /// Set when a club suggests it. Then an admin must approve.
  final String? clubId;
}

class ExternalReport {
  const ExternalReport({required this.eventId, required this.title, required this.reason});
  final String eventId, title, reason;
}

abstract interface class ExternalEventsRepository {
  Future<List<ExternalEvent>> search(ExternalFilter filter);
  Future<ExternalEvent> byId(String id);
  Future<List<ExternalEvent>> saved();
  Future<void> setSaved(String id, bool saved);
  Future<void> report(String id, String reason);
  Future<void> save(ExternalDraft draft, {String? id});

  // Admin
  Future<List<ExternalEvent>> waiting();
  Future<List<ExternalReport>> openReports();
  Future<void> review(String id, {required bool approve, String? reason});
  Future<void> remove(String id);
  Future<void> resolveReports(String id);
}
