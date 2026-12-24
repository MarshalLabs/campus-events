import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/json_cache.dart';
import '../../../core/error/guard.dart';
import '../../events/data/supabase_events.dart';
import '../domain/registration.dart';

class SupabaseRegistrations implements RegistrationRepository {
  SupabaseRegistrations(this._db, this._cache);
  final SupabaseClient _db;
  final JsonCache _cache;

  @override
  Future<List<MyEvent>> mine() async {
    // Organizers may read other people's rows for their events, so always filter to this user.
    final me = _db.auth.currentUser?.id ?? '';
    final both = await _cache.through('mine', () => Future.wait([
          _db.from('registrations').select('status, event:events($eventFields)').eq('user_id', me).neq('status', 'cancelled'),
          _db.from('attendance').select('event:events($eventFields)').eq('user_id', me),
        ]));
    final attended = {for (final j in both[1]) j['event']['id'] as String: j['event'] as Map<String, dynamic>};
    final list = [
      for (final j in both[0])
        MyEvent(event: eventFrom(j['event']), status: RegistrationStatus.values.byName(j['status']), attended: attended.remove(j['event']['id']) != null),
    ];
    // What remains are walk-ins.
    list.addAll(attended.values.map((e) => MyEvent(event: eventFrom(e), status: null, attended: true)));
    return list..sort((a, b) => a.event.startsAt.compareTo(b.event.startsAt));
  }

  @override
  Future<RegistrationStatus> register(String eventId, {bool external = false}) async => RegistrationStatus.values
      .byName(await guard(() => _db.rpc('register_for_event', params: {'p_event': eventId, 'p_source': external ? 'external' : 'app'})));

  @override
  Future<void> cancel(String eventId) => guard(() => _db.rpc('cancel_registration', params: {'p_event': eventId}));
}
