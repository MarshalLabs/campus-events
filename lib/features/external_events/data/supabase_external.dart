import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/json_cache.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../domain/external_event.dart';

ExternalEvent externalFrom(Map<String, dynamic> j) => ExternalEvent(
      id: j['id'], titleAr: j['title_ar'], titleEn: j['title_en'], descriptionAr: j['description_ar'], descriptionEn: j['description_en'],
      type: ExternalType.values.byName(j['type']), field: ExternalField.values.byName(j['field']), organizer: j['organizer_name'],
      startsAt: DateTime.parse(j['starts_at']), endsAt: DateTime.parse(j['ends_at']), deadline: DateTime.parse(j['registration_deadline']),
      isOnline: j['is_online'], city: j['city'], place: j['place'], lat: (j['lat'] as num?)?.toDouble(), lng: (j['lng'] as num?)?.toDouble(),
      fee: (j['fee'] as num).toDouble(), eligibility: j['eligibility'], teamSize: j['team_size'], officialUrl: j['official_url'],
      status: ExternalStatus.values.byName(j['status']), clubId: j['suggested_by_club_id'], createdBy: j['created_by'], rejectionReason: j['rejection_reason']);

class SupabaseExternal implements ExternalEventsRepository {
  SupabaseExternal(this._db, this._cache);
  final SupabaseClient _db;
  final JsonCache _cache;
  String get _me => _db.auth.currentUser?.id ?? '';

  @override
  Future<List<ExternalEvent>> search(ExternalFilter f) async {
    Future<dynamic> fetch() => _db.rpc('search_external_events',
        params: {'p_query': f.query, 'p_type': f.type?.name, 'p_field': f.field?.name, 'p_free': f.free, 'p_online': f.online});
    final rows = f == const ExternalFilter() ? await _cache.through('external', fetch) : await guard(fetch);
    return [for (final j in rows) externalFrom(j)];
  }

  @override
  Future<ExternalEvent> byId(String id) async => externalFrom(await _cache.through('external:$id', () => _db.from('external_events').select().eq('id', id).single()));

  @override
  Future<List<ExternalEvent>> saved() async => [
        for (final j in await _cache.through('saved', () => _db.from('saved_external_events').select('external_events(*)').eq('user_id', _me)))
          if (j['external_events'] != null) externalFrom(j['external_events'])
      ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  @override
  Future<void> setSaved(String id, bool saved) => guard(() async {
        final t = _db.from('saved_external_events');
        saved ? await t.insert({'external_event_id': id}) : await t.delete().eq('external_event_id', id).eq('user_id', _me);
      });

  @override
  Future<void> report(String id, String reason) => guard(() => _db.from('external_event_reports').insert({'external_event_id': id, 'reason': reason.trim()}));

  @override
  Future<void> save(ExternalDraft d, {String? id}) => guard(() async {
        final row = {
          'title_ar': d.titleAr, 'title_en': d.titleEn, 'description_ar': d.descriptionAr, 'description_en': d.descriptionEn, 'type': d.type.name,
          'field': d.field.name, 'organizer_name': d.organizer, 'starts_at': d.startsAt.toUtc().toIso8601String(), 'ends_at': d.endsAt.toUtc().toIso8601String(),
          'registration_deadline': d.deadline.toUtc().toIso8601String(), 'is_online': d.isOnline, 'city': d.city, 'place': d.place, 'fee': d.fee,
          'eligibility': d.eligibility, 'team_size': d.teamSize, 'official_url': d.officialUrl,
        };
        if (id == null) return _db.from('external_events').insert({...row, 'suggested_by_club_id': d.clubId});
        final changed = await _db.from('external_events').update(row).eq('id', id).select('id');
        if (changed.isEmpty) throw const Failure(FailureKind.notAllowed);
      });

  @override
  Future<List<ExternalEvent>> waiting() async =>
      [for (final j in await guard(() => _db.from('external_events').select().eq('status', 'pending').order('starts_at'))) externalFrom(j)];

  @override
  Future<List<ExternalReport>> openReports() async => [
        for (final j in await guard(() => _db.from('external_event_reports').select('reason, external_event_id, external_events(title_ar)').isFilter('resolved_at', null).neq('user_id', _me)))
          ExternalReport(eventId: j['external_event_id'], title: j['external_events']?['title_ar'] ?? '', reason: j['reason'])
      ];

  @override
  Future<void> review(String id, {required bool approve, String? reason}) =>
      guard(() => _db.rpc('review_external', params: {'p_id': id, 'p_approve': approve, 'p_reason': reason}));
  @override
  Future<void> remove(String id) => guard(() => _db.rpc('remove_external', params: {'p_id': id}));
  @override
  Future<void> resolveReports(String id) => guard(() => _db.rpc('resolve_reports', params: {'p_id': id}));
}
