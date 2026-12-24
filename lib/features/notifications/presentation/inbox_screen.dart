import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/account_button.dart';
import '../../workspace/workspace.dart';
import '../domain/notifications.dart';
import 'providers.dart';

IconData _icon(AppNotification n) => switch (n.targetType) {
      'channel' => Icons.campaign_outlined, 'absence' => Icons.description_outlined, 'external_event' => Icons.public_rounded,
      'review_event' || 'review_external' => Icons.fact_check_outlined, _ => Icons.event_outlined,
    };

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key, this.page = false});

  /// True in the Club and Admin workspaces, where it opens from the account button.
  final bool page;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.colors, d = context.dates, now = ref.watch(clockProvider);
    final actions = Row(mainAxisSize: MainAxisSize.min, children: [
      if (ref.watch(unreadInboxProvider) > 0)
        Padding(
          padding: const EdgeInsetsDirectional.only(end: Space.sm),
          child: CircleAction(
            tooltip: l.markAllRead, icon: Icons.done_all_rounded,
            onPressed: () => ref.read(notificationsRepositoryProvider).markAllRead().catchError((Object e) => context.mounted ? context.sayError(e) : null),
          ),
        ),
      CircleAction(tooltip: l.notificationSettings, onPressed: () => context.push('/notification-settings'), icon: Icons.tune_rounded),
    ]);
    return Scaffold(
      body: Column(children: [
        page ? PageHeader(title: l.inbox, action: actions) : TabHeader(leading: const AccountButton(), title: l.inbox, action: actions),
        Expanded(
          child: AsyncView(
            value: ref.watch(inboxProvider), onRetry: () => ref.invalidate(inboxProvider),
            builder: (list) => list.isEmpty
                ? EmptyState(icon: Icons.inbox_outlined, title: l.noNotifications, body: l.noNotificationsBody)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: Space.xl), itemCount: list.length,
                    itemBuilder: (_, i) {
                      final n = list[i], quiet = context.text.bodySmall!.copyWith(color: c.muted);
                      return MergeSemantics(
                        child: Semantics(
                          button: true,
                          child: InkWell(
                            onTap: () {
                              if (!n.isRead) ref.read(notificationsRepositoryProvider).markRead(n.id).ignore();
                              ref.read(linkOpenerProvider)(GoRouter.of(context), routeFor(n.targetType, n.targetId));
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Space.edge, vertical: Space.md),
                              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Container(width: 44, height: 44, decoration: BoxDecoration(color: n.isRead ? c.soft : c.tint, shape: BoxShape.circle), child: Icon(_icon(n), size: 22, color: n.isRead ? c.muted : c.onTint)),
                                const SizedBox(width: 14),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(n.title, style: n.isRead ? context.text.bodyLarge : context.text.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                                  if (n.body.isNotEmpty) Text(n.body, style: context.text.bodyMedium),
                                  Text(Dates.sameDay(n.createdAt, now) ? d.time(n.createdAt) : '${d.date(n.createdAt)}${context.comma}${d.time(n.createdAt)}', style: quiet),
                                ])),
                                if (!n.isRead) Padding(padding: const EdgeInsetsDirectional.only(start: Space.sm), child: StatusTag(l.newLabel, tone: Tone.success)),
                              ]),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ]),
    );
  }
}
