import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/providers.dart';
import '../../notifications/presentation/providers.dart';
import '../../workspace/workspace.dart';
import 'providers.dart';

/// What the person calls this workspace: their club's name, Admin, or Student.
String workspaceName(BuildContext context, WidgetRef ref, Workspace w) => switch (w.kind) {
      WorkspaceKind.student => context.l.workspaceStudent,
      WorkspaceKind.admin => context.l.workspaceAdmin,
      WorkspaceKind.club => (ref.watch(clubsProvider).value ?? const <Club>[]).where((c) => c.id == w.clubId).firstOrNull?.name(context.lang) ?? context.l.club,
    };

/// Opens the account sheet. A dot says there are unread notifications where the
/// workspace has no Inbox tab.
class AccountButton extends ConsumerWidget {
  const AccountButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, name = ref.watch(profileProvider).value?.fullName ?? '', w = ref.watch(workspaceProvider);
    final unread = w.kind == WorkspaceKind.student ? 0 : ref.watch(unreadInboxProvider);
    return Semantics(
      button: true, label: [l.account, name, if (unread > 0) l.unreadCount(unread)].join(context.comma), excludeSemantics: true,
      onTap: () => _open(context, ref),
      child: Tooltip(
        message: l.account, excludeFromSemantics: true,
        child: InkWell(
          key: const Key('account'), onTap: () => _open(context, ref), customBorder: RoundedRectangleBorder(borderRadius: archRadius(Sizes.touch, foot: Corner.sm)),
          child: Badge(isLabelVisible: unread > 0, smallSize: 14, backgroundColor: context.colors.badge, child: LetterArch(name)),
        ),
      ),
    );
  }

  void _open(BuildContext context, WidgetRef ref) {
    ref.invalidate(profileProvider); // A new role, such as club president, shows here without a restart.
    showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, useRootNavigator: true, builder: (_) => const _AccountSheet());
  }
}

class _AccountSheet extends ConsumerWidget {
  const _AccountSheet();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, p = ref.watch(profileProvider).value, now = ref.watch(workspaceProvider), unread = ref.watch(unreadInboxProvider);
    if (p == null) return const SizedBox.shrink();
    final all = workspacesFor(p), router = GoRouter.of(context);
    void leave(void Function() then) {
      Navigator.pop(context);
      then();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.edge),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        MergeSemantics(child: Row(children: [
          LetterArch(p.fullName ?? '', size: 56),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.fullName ?? '', style: context.text.titleLarge),
            if (p.studentNumber != null) Text(ltr(p.studentNumber!), style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
          ])),
        ])),
        if (all.length > 1) ...[
          SectionTitle(l.switchTo),
          for (final w in all)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: MergeSemantics(child: Semantics(
                selected: w == now, button: true, inMutuallyExclusiveGroup: true,
                child: Material(
                  color: w == now ? context.colors.tint : context.colors.soft, borderRadius: Corner.medium, clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg),
                    leading: LineIcon(switch (w.kind) { WorkspaceKind.student => GateIcon.person, WorkspaceKind.club => GateIcon.people, WorkspaceKind.admin => GateIcon.review }, color: context.colors.onTint),
                    title: Text(workspaceName(context, ref, w), style: context.text.titleSmall), trailing: w == now ? LineIcon(GateIcon.check, color: context.colors.onTint) : null,
                    onTap: () => leave(() {
                      ref.read(workspaceProvider.notifier).open(w);
                      router.go(w.home);
                    }),
                  ),
                ),
              )),
            ),
        ],
        const SizedBox(height: Space.sm),
        if (now.kind != WorkspaceKind.student)
          LinkRow(icon: GateIcon.inbox, label: l.inbox, trailing: unread > 0 ? Badge(backgroundColor: context.colors.badge, label: Text('$unread', semanticsLabel: l.unreadCount(unread))) : null, onTap: () => leave(() => router.push('/notifications'))),
        LinkRow(icon: Icons.settings_outlined, label: l.settings, onTap: () => leave(() => router.push('/settings'))),
        LinkRow(
          icon: Icons.logout_rounded, label: l.signOut, trailing: const SizedBox.shrink(),
          onTap: () async {
            if (!await confirm(context, title: l.signOutTitle, yes: l.signOut)) return;
            final auth = ref.read(authRepositoryProvider);
            await stopPush(ref);
            await auth.signOut();
          },
        ),
      ]),
    );
  }
}
