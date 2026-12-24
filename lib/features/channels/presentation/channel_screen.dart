import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/files.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/providers.dart';
import '../../events/presentation/providers.dart';
import '../domain/channel.dart';
import 'providers.dart';

const maxFileBytes = 10 * 1024 * 1024;

class ChannelScreen extends ConsumerWidget {
  const ChannelScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, event = ref.watch(eventProvider(eventId)).value, p = ref.watch(profileProvider).value;
    final canPost = event != null && p != null && (p.leads(event.club.id) || p.canManage(event.club.facultyId));
    final muted = ref.watch(mutedProvider(eventId)).value ?? false;
    // Reading the channel clears its unread count.
    ref.listen(channelProvider(eventId), (_, next) async {
      if (!next.hasValue) return;
      try {
        await ref.read(channelRepositoryProvider).markRead(eventId);
        ref.invalidate(unreadProvider);
      } catch (_) {} // The count stays; the posts are still readable.
    });
    return Scaffold(
      appBar: AppBar(
        title: Text(event?.title(context.lang) ?? l.channel),
        actions: [
          IconButton(
            tooltip: muted ? l.unmute : l.mute, icon: Icon(muted ? Icons.notifications_off_outlined : Icons.notifications_active_outlined),
            onPressed: () async {
              try {
                await ref.read(channelRepositoryProvider).setMuted(eventId, !muted);
                ref.invalidate(mutedProvider(eventId));
                if (context.mounted) context.say(muted ? l.unmuted : l.mutedNote);
              } catch (e) {
                if (context.mounted) context.sayError(e);
              }
            },
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: AsyncView(
            value: ref.watch(channelProvider(eventId)), onRetry: () => ref.invalidate(channelProvider(eventId)),
            builder: (posts) => posts.isEmpty
                ? EmptyState(icon: Icons.campaign_outlined, title: l.noPosts, body: canPost ? l.noPostsOrganizer : l.noPostsStudent)
                : ListView.separated(padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.huge), itemCount: posts.length, separatorBuilder: (_, _) => const SizedBox(height: Space.md),
                    itemBuilder: (_, i) => PostTile(posts[i], canManage: canPost)),
          ),
        ),
        const OfflineBanner(),
      ]),
      bottomNavigationBar: canPost
          ? BottomAction(child: FilledButton.icon(onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => PostComposer(eventId: eventId)), icon: const Icon(Icons.edit_outlined), label: Text(l.newPost)))
          : BottomAction(child: Text(l.readOnlyChannel, style: context.text.bodySmall!.copyWith(color: context.colors.muted), textAlign: TextAlign.center)),
    );
  }
}

class PostTile extends ConsumerWidget {
  const PostTile(this.post, {super.key, required this.canManage});
  final ChannelPost post;
  final bool canManage;

  Future<void> _do(BuildContext context, WidgetRef ref, String action) async {
    final l = context.l, repo = ref.read(channelRepositoryProvider);
    try {
      switch (action) {
        case 'pin':
          await repo.edit(post.id, pinned: !post.isPinned);
        case 'edit':
          final text = await askText(context, title: l.editPost, label: l.postText, action: l.save, initial: post.body);
          if (text != null) await repo.edit(post.id, body: text);
        case 'delete':
          if (await confirm(context, title: l.deletePostTitle, yes: l.delete, danger: true)) await repo.delete(post.id);
      }
    } catch (e) {
      if (context.mounted) context.sayError(e);
    }
  }

  Future<void> _open(BuildContext context, Future<Uri> Function() link) async {
    try {
      if (!await launchUrl(await link(), mode: LaunchMode.externalApplication) && context.mounted) context.say(context.l.linkFailed);
    } catch (e) {
      if (context.mounted) context.sayError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.colors, p = post, d = context.dates, alert = p.kind == PostKind.alert;
    return Material(
      color: alert ? c.warningSoft : c.surface,
      shape: RoundedRectangleBorder(borderRadius: Corner.medium, side: BorderSide(color: alert ? c.warning : c.line)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(Space.lg, Space.sm, Space.xs, Space.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Wrap(spacing: Space.sm, runSpacing: Space.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
                if (alert) StatusTag(l.alert, icon: Icons.warning_amber_rounded, tone: Tone.warning),
                if (p.isPinned) StatusTag(l.pinned, icon: Icons.push_pin_outlined),
                Text('${d.date(p.createdAt)} · ${d.time(p.createdAt)}${p.isEdited ? ' · ${l.edited}' : ''}', style: context.text.labelSmall!.copyWith(color: alert ? c.warning : c.muted)),
              ]),
            ),
            if (canManage)
              PopupMenuButton<String>(tooltip: l.postOptions, onSelected: (a) => _do(context, ref, a), itemBuilder: (_) => [
                PopupMenuItem(value: 'pin', child: Text(p.isPinned ? l.unpin : l.pin)),
                if (p.systemKind == null) PopupMenuItem(value: 'edit', child: Text(l.edit)),
                PopupMenuItem(value: 'delete', child: Text(l.delete)),
              ])
            else
              const SizedBox(height: Sizes.touch - Space.md),
          ]),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Space.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              UserText(p.text(context.lang), style: context.text.bodyLarge),
              if (p.linkUrl != null) TextButton.icon(onPressed: () => _open(context, () async => Uri.parse(p.linkUrl!)), icon: const Icon(Icons.link_rounded), label: Text(ltr(Uri.parse(p.linkUrl!).host))),
              if (p.attachment != null) TextButton.icon(onPressed: () => _open(context, () => ref.read(channelRepositoryProvider).attachmentLink(p.attachment!)), icon: const Icon(Icons.attach_file_rounded), label: Text(ltr(p.attachmentName!))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class PostComposer extends ConsumerStatefulWidget {
  const PostComposer({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<PostComposer> createState() => _PostComposerState();
}

class _PostComposerState extends ConsumerState<PostComposer> {
  final _key = GlobalKey<FormState>(), _text = TextEditingController(), _link = TextEditingController();
  PostKind _kind = PostKind.message;
  ChosenFile? _file;

  @override
  void dispose() {
    _text.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    final f = await ref.read(filePickerProvider)();
    if (f == null || !mounted) return;
    if (f.mime == null) return context.say(context.l.fileTypes);
    if (f.size > maxFileBytes) return context.say(context.l.fileTooBig);
    setState(() => _file = f);
  }

  Future<void> _send() async {
    if (!_key.currentState!.validate()) return;
    final f = _file;
    await ref.read(channelRepositoryProvider).post(widget.eventId,
        NewPost(kind: _kind, body: _text.text.trim(), linkUrl: _link.text.trim().isEmpty ? null : _link.text.trim(), fileName: f?.name, fileBytes: f == null ? null : await f.read(), mimeType: f?.mime));
    if (!mounted) return;
    context.say(context.l.posted);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _key,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.newPost, style: context.text.titleLarge),
          const SizedBox(height: Space.md),
          SegmentedButton<PostKind>(
            segments: [ButtonSegment(value: PostKind.message, icon: const Icon(Icons.chat_bubble_outline_rounded), label: Text(l.message)), ButtonSegment(value: PostKind.alert, icon: const Icon(Icons.warning_amber_rounded), label: Text(l.alert))],
            selected: {_kind}, showSelectedIcon: false, onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: Space.xs),
          Text(_kind == PostKind.alert ? l.alertHelp : l.messageHelp, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
          FormText(controller: _text, label: l.postText, lines: 3, max: 2000),
          FormText(controller: _link, label: l.link, required: false, type: TextInputType.url, ltrText: true, validator: (v) => httpsError(context, v)),
          const SizedBox(height: Space.md),
          if (_file == null)
            OutlinedButton.icon(onPressed: _attach, icon: const Icon(Icons.attach_file_rounded), label: Text(l.attachFile))
          else
            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.insert_drive_file_outlined), title: Text(ltr(_file!.name)), trailing: IconButton(tooltip: l.removeFile, onPressed: () => setState(() => _file = null), icon: const Icon(Icons.close_rounded))),
          const SizedBox(height: Space.lg),
          BusyButton(label: _kind == PostKind.alert ? l.sendAlert : l.sendMessage, onPressed: _send),
        ]),
      ),
    );
  }
}
