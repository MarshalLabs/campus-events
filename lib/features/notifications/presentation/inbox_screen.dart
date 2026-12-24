import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../domain/notifications.dart';
import 'providers.dart';

IconData _icon(AppNotification n) => switch (n.targetType) {
      'channel' => Icons.campaign_outlined, 'absence' => Icons.description_outlined, 'external_event' => Icons.public_rounded,
      'review_event' || 'review_external' => Icons.fact_check_outlined, _ => Icons.event_outlined,
    };

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.colors, d = context.dates;
    return Scaffold(
      appBar: AppBar(title: Text(l.inbox), actions: [
        if (ref.watch(unreadInboxProvider) > 0)
          IconButton(
            tooltip: l.markAllRead, icon: const Icon(Icons.done_all_rounded),
            onPressed: () => ref.read(notificationsRepositoryProvider).markAllRead().catchError((Object e) => context.mounted ? context.sayError(e) : null),
          ),
        IconButton(tooltip: l.notificationSettings, onPressed: () => context.push('/notification-settings'), icon: const Icon(Icons.settings_outlined)),
      ]),
      body: AsyncView(
        value: ref.watch(inboxProvider), onRetry: () => ref.invalidate(inboxProvider),
        builder: (list) => list.isEmpty
            ? EmptyState(icon: Icons.inbox_outlined, title: l.noNotifications, body: l.noNotificationsBody)
            : ListView.separated(
                itemCount: list.length, separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, i) {
                  final n = list[i];
                  return MergeSemantics(
                    child: ListTile(
                      tileColor: n.isRead ? null : c.soft, contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.xs),
                      leading: Icon(_icon(n), color: c.primary),
                      title: Text(n.title, style: n.isRead ? context.text.bodyLarge : context.text.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                      subtitle: Text('${n.body}\n${d.date(n.createdAt)} · ${d.time(n.createdAt)}'),
                      trailing: n.isRead ? null : StatusTag(l.newLabel, icon: Icons.circle, tone: Tone.accent),
                      onTap: () {
                        if (!n.isRead) ref.read(notificationsRepositoryProvider).markRead(n.id).ignore();
                        context.push(routeFor(n.targetType, n.targetId));
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
