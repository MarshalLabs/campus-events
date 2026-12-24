import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/json_cache.dart';
import '../../../core/error/guard.dart';
import '../../events/data/supabase_events.dart';
import '../domain/points.dart';

Activity activityFrom(Map<String, dynamic> j) {
  final ledger = (j['points_ledger'] as List).cast<Map<String, dynamic>>();
  final reversal = ledger.where((l) => l['kind'] == 'reversal').firstOrNull;
  final sub = j['points_submissions'] as Map<String, dynamic>?;
  return Activity(
    attendanceId: j['id'], event: eventFrom(j['event']), checkedInAt: DateTime.parse(j['checked_in_at']),
    points: ledger.fold(0, (s, l) => s + (l['amount'] as int)), isReversed: reversal != null, reversalReason: reversal?['reason'],
    submission: sub == null ? SubmissionStatus.notSubmitted : SubmissionStatus.values.byName(sub['status']));
}

class SupabasePoints implements PointsRepository {
  SupabasePoints(this._db, this._cache);
  final SupabaseClient _db;
  final JsonCache _cache;
  @override
  Future<List<Activity>> activities() async => [
        for (final j in await _cache.through('activities', () => _db.from('attendance')
            .select('id, checked_in_at, event:events($eventFields), points_ledger(kind, amount, reason), points_submissions(status)')
            .eq('user_id', _db.auth.currentUser?.id ?? '').order('checked_in_at', ascending: false)))
          activityFrom(j)
      ];
}

/// The student hands in a paper form, then ticks the activity here.
class PaperSubmitter implements PointsSubmitter {
  PaperSubmitter(this._db);
  final SupabaseClient _db;
  @override
  Future<void> submit(String attendanceId) => guard(() => _db.from('points_submissions').insert({'attendance_id': attendanceId}));
  @override
  Future<void> undo(String attendanceId) => guard(() => _db.from('points_submissions').delete().eq('attendance_id', attendanceId));
}
