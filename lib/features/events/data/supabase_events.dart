import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/json_cache.dart';
import '../../../core/error/guard.dart';
import '../../auth/data/supabase_auth.dart';
import '../../campus_map/data/places_data.dart';
import '../domain/event.dart';

const eventFields = '*, registered_count, club:clubs(*), faculty:faculties(*), place:locations(*, parent:parent_id(*)), booth:event_booths(*)';

DateTime? dateOrNull(dynamic v) => v == null ? null : DateTime.parse(v as String);

Club clubFrom(Map<String, dynamic> j) => Club(id: j['id'], nameAr: j['name_ar'], nameEn: j['name_en'], facultyId: j['faculty_id'],
    description: j['description'], logoUrl: j['logo_url'], contact: j['contact'], isActive: j['is_active'] ?? true);

Event eventFrom(Map<String, dynamic> j) => Event(
      id: j['id'], club: clubFrom(j['club']), faculty: j['faculty'] == null ? null : facultyFrom(j['faculty']),
      place: j['place'] == null ? null : placeFrom(j['place']), booth: j['booth'] == null ? null : boothFrom(j['booth']),
      titleAr: j['title_ar'], titleEn: j['title_en'], descriptionAr: j['description_ar'], descriptionEn: j['description_en'],
      type: EventType.values.byName(j['type']), status: EventStatus.values.byName(j['status']),
      startsAt: DateTime.parse(j['starts_at']), endsAt: DateTime.parse(j['ends_at']),
      checkInOpensAt: DateTime.parse(j['check_in_opens_at']), checkInClosesAt: DateTime.parse(j['check_in_closes_at']),
      checkInRadius: j['check_in_radius_m'], capacity: j['capacity'], points: j['points'], registrationUrl: j['registration_url'],
      allowsWalkIns: j['allows_walk_ins'], excusesAbsence: j['excuses_absence'], coverUrl: j['cover_url'], rejectionReason: j['rejection_reason'],
      registeredCount: j['registered_count'] ?? 0, createdAt: dateOrNull(j['created_at']));

class SupabaseEvents implements EventsRepository {
  SupabaseEvents(this._db, this._cache);
  final SupabaseClient _db;
  final JsonCache _cache;

  @override
  Future<List<Event>> upcoming() async => [for (final j in await _cache.through('events', () => _db.rpc('search_events').select(eventFields))) eventFrom(j)];

  @override
  Future<List<Event>> search(EventFilter f) async => [
        for (final j in await guard(() => _db.rpc('search_events', params: {
              'p_query': f.query, 'p_type': f.type?.name, 'p_club': f.clubId, 'p_faculty': f.facultyId,
              'p_from': f.from?.toUtc().toIso8601String(), 'p_to': f.to?.toUtc().toIso8601String(),
            }).select(eventFields)))
          eventFrom(j)
      ];

  @override
  Future<Event> byId(String id) async => eventFrom(await _cache.through('event:$id', () => _db.from('events').select(eventFields).eq('id', id).single()));

  @override
  Future<List<Club>> clubs() async => [for (final j in await _cache.through('clubs', () => _db.from('clubs').select().order('name_ar'))) clubFrom(j)];
}
