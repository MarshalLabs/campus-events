import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../events/data/supabase_events.dart';
import '../../events/domain/event.dart';
import '../domain/organizer.dart';

class SupabaseOrganizer implements OrganizerRepository {
  SupabaseOrganizer(this._db);
  final SupabaseClient _db;

  @override
  Future<List<Event>> clubEvents(String clubId) async =>
      [for (final j in await guard(() => _db.from('events').select(eventFields).eq('club_id', clubId).order('starts_at', ascending: false))) eventFrom(j)];

  @override
  Future<String> saveEvent(EventDraft d, {String? id}) => guard(() async {
        final row = <String, dynamic>{
          'location_id': d.placeId, 'title_ar': d.titleAr, 'title_en': d.titleEn, 'description_ar': d.descriptionAr, 'description_en': d.descriptionEn,
          'type': d.type.name, 'starts_at': d.startsAt.toUtc().toIso8601String(), 'ends_at': d.endsAt.toUtc().toIso8601String(), 'capacity': d.capacity,
          'registration_url': d.registrationUrl, 'allows_walk_ins': d.allowsWalkIns, 'check_in_radius_m': d.checkInRadius, 'faculty_id': ?d.facultyId, 'cover_url': d.coverUrl,
        };
        var eventId = id;
        if (eventId == null) {
          eventId = (await _db.from('events').insert({...row, 'club_id': d.clubId}).select('id').single())['id'] as String;
        } else {
          final done = await _db.from('events').update(row).eq('id', eventId).select('id');
          if (done.isEmpty) throw const Failure(FailureKind.notAllowed);
        }
        // Touch the booth only when it changed, because each change alerts students.
        final booth = await _db.from('event_booths').select('name, lat, lng').eq('event_id', eventId).maybeSingle();
        if (d.hasBooth) {
          if (booth == null || booth['name'] != d.boothName || booth['lat'] != d.boothLat || booth['lng'] != d.boothLng) {
            await _db.from('event_booths').upsert({'event_id': eventId, 'name': d.boothName, 'lat': d.boothLat, 'lng': d.boothLng}, onConflict: 'event_id');
          }
        } else if (booth != null) {
          await _db.from('event_booths').delete().eq('event_id', eventId);
        }
        return eventId;
      });

  @override
  Future<void> submit(String id) => guard(() => _db.rpc('submit_event', params: {'p_event': id}));
  @override
  Future<void> cancel(String id) => guard(() => _db.rpc('cancel_event', params: {'p_event': id}));

  @override
  Future<List<Attendee>> roster(String id) async => [
        for (final j in await guard<dynamic>(() => _db.rpc('event_roster', params: {'p_event': id})))
          Attendee(userId: j['user_id'], name: j['full_name'] ?? '', studentNumber: j['student_number'] ?? '', status: j['status'], attendanceId: j['attendance_id'],
              checkedInAt: dateOrNull(j['checked_in_at']), isManual: j['method'] == 'manual', reason: j['reason'])
      ];

  @override
  Future<void> saveClub(String id, {String? description, String? contact, String? logoUrl}) => guard(() async {
        final rows = await _db.from('clubs').update({'description': ?description, 'contact': ?contact, 'logo_url': ?logoUrl}).eq('id', id).select('id');
        if (rows.isEmpty) throw const Failure(FailureKind.notAllowed);
      });

  @override
  Future<String> uploadImage(String clubId, Uint8List bytes, String mimeType, {String name = 'logo'}) => guard(() async {
        final path = '$clubId/${name}_${DateTime.now().millisecondsSinceEpoch}.${mimeType.split('/').last}';
        await _db.storage.from('public-media').uploadBinary(path, bytes, fileOptions: FileOptions(contentType: mimeType));
        return _db.storage.from('public-media').getPublicUrl(path);
      });
}
