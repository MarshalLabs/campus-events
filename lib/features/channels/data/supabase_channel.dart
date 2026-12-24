import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/json_cache.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../domain/channel.dart';

ChannelPost postFrom(Map<String, dynamic> j) => ChannelPost(id: j['id'], eventId: j['event_id'], kind: PostKind.values.byName(j['kind']), body: j['body'],
    createdAt: DateTime.parse(j['created_at']), linkUrl: j['link_url'], attachment: j['attachment_url'], isPinned: j['is_pinned'],
    isEdited: j['edited_at'] != null, systemKind: j['system_kind']);

class SupabaseChannel implements ChannelRepository {
  SupabaseChannel(this._db, this._cache);
  final SupabaseClient _db;
  final JsonCache _cache;

  Future<List<ChannelPost>> _load(String eventId) async => [
        for (final j in await _cache.through('channel:$eventId', () => _db.from('channel_posts').select().eq('event_id', eventId)
            .order('is_pinned', ascending: false).order('created_at', ascending: false).limit(200)))
          postFrom(j)
      ];

  @override
  Stream<List<ChannelPost>> watch(String eventId) {
    late final StreamController<List<ChannelPost>> out;
    RealtimeChannel? live;
    Future<void> reload() async {
      try {
        final posts = await _load(eventId);
        if (!out.isClosed) out.add(posts);
      } catch (e, s) {
        if (!out.isClosed) out.addError(e, s);
      }
    }

    out = StreamController(
      onListen: () {
        reload();
        // Any change reloads the list, so what is shown always passed the server's read rules.
        live = _db.channel('posts:$eventId:${DateTime.now().microsecondsSinceEpoch}').onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'channel_posts',
            filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'event_id', value: eventId), callback: (_) => reload())
          ..subscribe((status, _) {
            // Catches anything that changed while the connection was opening or down.
            if (status == RealtimeSubscribeStatus.subscribed) reload();
          });
      },
      onCancel: () async {
        if (live != null) await _db.removeChannel(live!);
        await out.close();
      },
    );
    return out.stream;
  }

  @override
  Future<void> post(String eventId, NewPost p) async {
        String? path;
        if (p.fileBytes != null) {
          final safe = (p.fileName ?? 'file').replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
          path = '$eventId/${DateTime.now().millisecondsSinceEpoch}_$safe';
          // Large files need more time. Nothing is posted until the file is there, so trying again never posts twice.
          await guard(() => _db.storage.from('channel-files').uploadBinary(path!, p.fileBytes!, fileOptions: FileOptions(contentType: p.mimeType)), limit: const Duration(minutes: 3));
        }
        await guard(() => _db.from('channel_posts').insert({'event_id': eventId, 'kind': p.kind.name, 'body': p.body.trim(), 'link_url': ?p.linkUrl, 'attachment_url': ?path}));
      }

  @override
  Future<void> edit(String postId, {String? body, bool? pinned}) => guard(() async {
        final rows = await _db.from('channel_posts').update({'body': ?body?.trim(), 'is_pinned': ?pinned}).eq('id', postId).select('id');
        if (rows.isEmpty) throw const Failure(FailureKind.notAllowed);
      });

  @override
  Future<void> delete(String postId) => guard(() async {
        // The file goes first: a deleted post must not leave its file readable.
        final file = (await _db.from('channel_posts').select('attachment_url').eq('id', postId).maybeSingle())?['attachment_url'] as String?;
        if (file != null) await _db.storage.from('channel-files').remove([file]);
        await _db.rpc('delete_channel_post', params: {'p_post': postId});
      });

  @override
  Future<bool> isMuted(String eventId) async =>
      (await guard(() => _db.from('channel_member_state').select('is_muted').eq('event_id', eventId).eq('user_id', _db.auth.currentUser!.id).maybeSingle()))?['is_muted'] ?? false;

  Future<void> _state(String eventId, Map<String, dynamic> v) =>
      guard(() => _db.from('channel_member_state').upsert({'event_id': eventId, 'user_id': _db.auth.currentUser!.id, ...v}, onConflict: 'event_id,user_id'));

  @override
  Future<void> setMuted(String eventId, bool muted) => _state(eventId, {'is_muted': muted});
  @override
  Future<void> markRead(String eventId) => _state(eventId, {'last_read_at': DateTime.now().toUtc().toIso8601String()});

  @override
  Future<Map<String, int>> unread() async =>
      {for (final j in await _cache.through('unread', () => _db.rpc('unread_channels'))) j['event_id'] as String: j['unread'] as int};

  @override
  Future<Uri> attachmentLink(String path) async => Uri.parse(await guard(() => _db.storage.from('channel-files').createSignedUrl(path, 300)));
}
