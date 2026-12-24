import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/guard.dart';
import '../domain/check_in.dart';

class SupabaseCheckIn implements CheckInRepository {
  SupabaseCheckIn(this._db);
  final SupabaseClient _db;

  @override
  Future<CheckInResult> scan(String token, {double? lat, double? lng}) async {
    final j = await guard(() => _db.rpc('check_in', params: {'p_token': token, 'p_lat': lat, 'p_lng': lng}));
    return CheckInResult(eventId: j['event_id'], titleAr: j['title_ar'], titleEn: j['title_en'], points: j['points']);
  }

  @override
  Future<CheckInToken> token(String eventId) async {
    final j = await guard(() => _db.rpc('issue_check_in_token', params: {'p_event': eventId}).single());
    return CheckInToken(j['token'], DateTime.parse(j['expires_at']));
  }

  @override
  Future<void> manual(String eventId, String studentNumber, String reason) =>
      guard(() => _db.rpc('manual_check_in', params: {'p_event': eventId, 'p_student_number': studentNumber, 'p_reason': reason}));

  @override
  Stream<int> watchCount(String eventId) {
    late final StreamController<int> out;
    RealtimeChannel? live;
    Timer? check;
    Future<void> reload() async {
      try {
        final n = await guard(() => _db.from('attendance').count().eq('event_id', eventId));
        if (!out.isClosed) out.add(n);
      } catch (e, s) {
        if (!out.isClosed) out.addError(e, s);
      }
    }

    out = StreamController(
      onListen: () {
        reload();
        check = Timer.periodic(const Duration(seconds: 10), (_) => reload()); // In case a live update is lost on a weak connection.
        live = _db.channel('attendance:$eventId:${DateTime.now().microsecondsSinceEpoch}').onPostgresChanges(event: PostgresChangeEvent.insert, schema: 'public', table: 'attendance',
            filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'event_id', value: eventId), callback: (_) => reload())
          ..subscribe((status, _) {
            // Catches anything that changed while the connection was opening or down.
            if (status == RealtimeSubscribeStatus.subscribed) reload();
          });
      },
      onCancel: () async {
        check?.cancel();
        if (live != null) await _db.removeChannel(live!);
        await out.close();
      },
    );
    return out.stream;
  }
}
