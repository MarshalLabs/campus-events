import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/admin/presentation/providers.dart';
import '../../features/auth/presentation/providers.dart';
import '../../features/channels/presentation/providers.dart';
import '../../features/notifications/presentation/providers.dart';
import '../../features/workspace/workspace.dart';
import '../art/icons.dart';
import '../widgets/ui.dart';

/// The tabs of one workspace.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell, required this.kind});
  final StatefulNavigationShell shell;
  final WorkspaceKind kind;
  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    _remember();
  }

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    _remember();
  }

  /// The tabs on screen decide the workspace, so a link can never leave the two apart.
  void _remember() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || ref.read(workspaceProvider).kind == widget.kind || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
        final p = ref.read(profileProvider).value;
        final own = p == null ? null : workspacesFor(p).where((w) => w.kind == widget.kind).firstOrNull;
        if (own != null) ref.read(workspaceProvider.notifier).open(own);
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l, shell = widget.shell;
    NavigationDestination tab(GateIcon icon, String label, {GateIcon? chosen, int count = 0, String? said}) {
      Widget badge(Widget child) => Badge(isLabelVisible: count > 0, offset: Offset(Directionality.of(context) == TextDirection.rtl ? -9 : 9, -6), label: Text('$count', semanticsLabel: said), child: child);
      return NavigationDestination(icon: badge(LineIcon(icon, weight: 1.8)), selectedIcon: badge(LineIcon(chosen ?? icon, weight: 2.3)), label: label);
    }

    final List<NavigationDestination> tabs;
    switch (widget.kind) {
      case WorkspaceKind.student:
        final posts = (ref.watch(unreadProvider).value ?? const {}).values.fold(0, (a, b) => a + b), inbox = ref.watch(unreadInboxProvider);
        tabs = [
          tab(GateIcon.home, l.tabHome, chosen: GateIcon.homeFilled), tab(GateIcon.map, l.tabMap),
          tab(GateIcon.calendar, l.tabMyEvents, count: posts, said: l.unreadCount(posts)), tab(GateIcon.inbox, l.tabInbox, count: inbox, said: l.unreadCount(inbox)),
        ];
      case WorkspaceKind.club:
        tabs = [tab(GateIcon.home, l.tabToday, chosen: GateIcon.homeFilled), tab(GateIcon.calendar, l.tabEvents), tab(GateIcon.people, l.tabClub)];
      case WorkspaceKind.admin:
        final waiting = ref.watch(waitingCountProvider);
        tabs = [
          tab(GateIcon.review, l.tabReview, count: waiting, said: l.waitingDecisions(waiting)), tab(GateIcon.calendar, l.tabEvents), tab(GateIcon.people, l.tabClubs),
          if (ref.watch(profileProvider).value?.isSuperAdmin ?? false) tab(GateIcon.person, l.tabPeople),
        ];
    }
    return Scaffold(
      body: Column(children: [Expanded(child: shell), const OfflineBanner()]),
      // Labels stop growing at 1.3x so four tabs still fit. Holding a tab shows its name large.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: NavigationBar(selectedIndex: shell.currentIndex.clamp(0, tabs.length - 1), destinations: tabs, onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex)),
      ),
    );
  }
}
