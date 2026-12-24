import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/json_cache.dart';
import '../../../core/error/guard.dart';
import '../domain/absence.dart';

class SupabaseAbsence implements AbsenceRepository {
  SupabaseAbsence(this._db, this._cache);
  final SupabaseClient _db;
  final JsonCache _cache;

  @override
  Future<List<AbsenceForm>> forEvent(String eventId) async => [
        for (final j in await _cache.through('absence:$eventId', () => _db.from('absence_forms').select().eq('event_id', eventId).order('created_at')))
          AbsenceForm(id: j['id'], courseName: j['course_name'], courseNumber: j['course_number'], doctorName: j['doctor_name'],
              submittedAt: j['form_submitted_at'] == null ? null : DateTime.parse(j['form_submitted_at']))
      ];

  @override
  Future<void> save(String eventId, AbsenceForm f) => guard(() async {
        final row = {'course_name': f.courseName.trim(), 'course_number': f.courseNumber.trim(), 'doctor_name': f.doctorName.trim()};
        f.id == null ? await _db.from('absence_forms').insert({...row, 'event_id': eventId}) : await _db.from('absence_forms').update(row).eq('id', f.id!);
      });

  @override
  Future<void> setSubmitted(String id, bool v) =>
      guard(() => _db.from('absence_forms').update({'form_submitted_at': v ? DateTime.now().toUtc().toIso8601String() : null}).eq('id', id));
  @override
  Future<void> delete(String id) => guard(() => _db.from('absence_forms').delete().eq('id', id));
}
