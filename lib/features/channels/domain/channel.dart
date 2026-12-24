import 'dart:typed_data';

enum PostKind { message, alert }

class ChannelPost {
  const ChannelPost({required this.id, required this.eventId, required this.kind, required this.body, required this.createdAt, this.linkUrl,
    this.attachment, this.isPinned = false, this.isEdited = false, this.systemKind});
  final String id, eventId, body;
  final PostKind kind;
  final DateTime createdAt;
  final String? linkUrl, attachment;
  final bool isPinned, isEdited;

  /// Set on automatic posts: time_changed, place_changed, time_place_changed, cancelled.
  final String? systemKind;
  String? get attachmentName => attachment?.split('/').last.replaceFirst(RegExp(r'^\d+_'), '');

  /// Automatic posts hold the Arabic line, then the English one.
  String text(String lang) {
    final lines = body.split('\n');
    return systemKind != null && lines.length == 2 ? lines[lang == 'ar' ? 0 : 1] : body;
  }
}

class NewPost {
  const NewPost({required this.kind, required this.body, this.linkUrl, this.fileName, this.fileBytes, this.mimeType});
  final PostKind kind;
  final String body;
  final String? linkUrl, fileName, mimeType;
  final Uint8List? fileBytes;
}

abstract interface class ChannelRepository {
  /// Pinned posts first, then newest first. Updates live.
  Stream<List<ChannelPost>> watch(String eventId);
  Future<void> post(String eventId, NewPost post);
  Future<void> edit(String postId, {String? body, bool? pinned});
  Future<void> delete(String postId);
  Future<bool> isMuted(String eventId);
  Future<void> setMuted(String eventId, bool muted);
  Future<void> markRead(String eventId);
  Future<Map<String, int>> unread();

  /// A link that works for a short time.
  Future<Uri> attachmentLink(String path);
}
