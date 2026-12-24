import '../../auth/domain/auth.dart';
import '../../campus_map/domain/place.dart';
import '../../registration/domain/registration.dart';

enum EventType { workshop, lecture, competition, volunteering, exhibition, sports, cultural, other }

enum EventStatus { draft, pending, published, completed, rejected, cancelled }

class Club {
  const Club({required this.id, required this.nameAr, required this.nameEn, this.facultyId, this.description, this.logoUrl, this.contact, this.isActive = true});
  final String id, nameAr, nameEn;
  final String? facultyId, description, logoUrl, contact;
  final bool isActive;
  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
}

class Event {
  const Event({required this.id, required this.club, required this.titleAr, required this.titleEn, required this.type, required this.status,
    required this.startsAt, required this.endsAt, required this.checkInOpensAt, required this.checkInClosesAt, this.faculty, this.place, this.booth,
    this.descriptionAr = '', this.descriptionEn = '', this.checkInRadius, this.capacity, this.points, this.registrationUrl, this.allowsWalkIns = false,
    this.excusesAbsence = false, this.coverUrl, this.rejectionReason, this.registeredCount = 0, this.createdAt});

  final String id, titleAr, titleEn, descriptionAr, descriptionEn;
  final Club club;
  final Faculty? faculty;
  final Place? place;
  final Booth? booth;
  final EventType type;
  final EventStatus status;
  final DateTime startsAt, endsAt, checkInOpensAt, checkInClosesAt;
  final int? checkInRadius, capacity, points;
  final String? registrationUrl, coverUrl, rejectionReason;
  final bool allowsWalkIns, excusesAbsence;
  final int registeredCount;
  final DateTime? createdAt;

  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
  String description(String lang) => lang == 'ar' ? descriptionAr : descriptionEn;
  bool get usesGoogleForm => registrationUrl != null;

  /// Null when there is no limit, or when the club's own form handles seats.
  int? get seatsLeft => capacity == null || usesGoogleForm ? null : (capacity! - registeredCount).clamp(0, capacity!);
  bool get isFull => seatsLeft == 0;

  bool isLive(DateTime now) => status == EventStatus.published && !now.isBefore(startsAt) && now.isBefore(endsAt);
  bool hasEnded(DateTime now) => status == EventStatus.completed || !now.isBefore(endsAt);
  bool checkInIsOpen(DateTime now) => status == EventStatus.published && !now.isBefore(checkInOpensAt) && !now.isAfter(checkInClosesAt);

  String placeName(String lang) => [booth?.name, place?.name(lang), place?.parent?.name(lang)].nonNulls.join(lang == 'ar' ? '، ' : ', ');

  /// The booth pin wins, because it is more exact than the building.
  ({double lat, double lng})? get point =>
      booth != null ? (lat: booth!.lat, lng: booth!.lng) : (place != null ? (lat: place!.lat, lng: place!.lng) : null);
}

/// The one status shown on a card or a row, most important first.
enum EventMark { cancelled, live, checkedIn, waitlisted, full, registered }

EventMark? eventMark(Event e, {RegistrationStatus? registration, bool attended = false, required DateTime now}) {
  if (e.status == EventStatus.cancelled) return EventMark.cancelled;
  if (e.isLive(now)) return EventMark.live;
  if (attended) return EventMark.checkedIn;
  if (registration == RegistrationStatus.waitlisted) return EventMark.waitlisted;
  if (registration == RegistrationStatus.registered) return e.hasEnded(now) ? null : EventMark.registered;
  return e.isFull && !e.hasEnded(now) ? EventMark.full : null;
}

/// Other events in the same hall at the same time.
List<Event> placeClashes(Event e, Iterable<Event> others) => e.place == null
    ? const []
    : others.where((o) => o.id != e.id && o.place?.id == e.place!.id && o.status != EventStatus.cancelled && o.startsAt.isBefore(e.endsAt) && e.startsAt.isBefore(o.endsAt)).toList();

/// The one main button on event details.
enum EventAction { register, openForm, joinWaitlist, waitlisted, getDirections, checkIn, attended, ended, cancelled }

EventAction eventAction(Event e, {RegistrationStatus? registration, required bool attended, required DateTime now}) {
  if (attended) return EventAction.attended;
  if (e.status == EventStatus.cancelled) return EventAction.cancelled;
  final registered = registration == RegistrationStatus.registered;
  if (e.checkInIsOpen(now) && (registered || e.allowsWalkIns)) return EventAction.checkIn;
  if (e.hasEnded(now)) return EventAction.ended;
  if (registered) return EventAction.getDirections;
  if (registration == RegistrationStatus.waitlisted) return EventAction.waitlisted;
  if (e.usesGoogleForm) return EventAction.openForm;
  return e.isFull ? EventAction.joinWaitlist : EventAction.register;
}

class HomeGroups {
  const HomeGroups(this.now, this.today, this.week, this.later);
  final List<Event> now, today, week, later;
  bool get isEmpty => now.isEmpty && today.isEmpty && week.isEmpty && later.isEmpty;
}

/// Splits upcoming events for Home. "Today" ends at midnight in Amman and "this
/// week" is the 7 days after it. [startOfDay] is midnight today in Amman.
HomeGroups groupForHome(List<Event> events, DateTime now, DateTime startOfDay) {
  final tomorrow = startOfDay.add(const Duration(days: 1)), weekEnd = startOfDay.add(const Duration(days: 8));
  final open = events.where((e) => e.status == EventStatus.published && now.isBefore(e.endsAt)).toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  final upcoming = open.where((e) => e.startsAt.isAfter(now));
  return HomeGroups(
    open.where((e) => !e.startsAt.isAfter(now)).toList(),
    upcoming.where((e) => e.startsAt.isBefore(tomorrow)).toList(),
    upcoming.where((e) => !e.startsAt.isBefore(tomorrow) && e.startsAt.isBefore(weekEnd)).toList(),
    upcoming.where((e) => !e.startsAt.isBefore(weekEnd)).toList(),
  );
}

class EventFilter {
  const EventFilter({this.query = '', this.type, this.clubId, this.facultyId, this.from, this.to});
  final String query;
  final EventType? type;
  final String? clubId, facultyId;
  final DateTime? from, to;
  int get count => [type, clubId, facultyId, from].nonNulls.length;

  @override
  bool operator ==(Object other) => other is EventFilter && other.query == query && other.type == type && other.clubId == clubId && other.facultyId == facultyId && other.from == from && other.to == to;
  @override
  int get hashCode => Object.hash(query, type, clubId, facultyId, from, to);
}

abstract interface class EventsRepository {
  Future<List<Event>> upcoming();
  Future<List<Event>> search(EventFilter filter);
  Future<Event> byId(String id);
  Future<List<Club>> clubs();
}
