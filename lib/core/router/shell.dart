import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/channels/presentation/providers.dart';
import '../widgets/ui.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final unread = (ref.watch(unreadProvider).value ?? const {}).values.fold(0, (a, b) => a + b);
    return Scaffold(
      body: Column(children: [Expanded(child: shell), const OfflineBanner()]),
      // Labels stop growing at 1.3x so four tabs still fit; every other text grows to 200%.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l.tabHome),
            NavigationDestination(icon: const Icon(Icons.map_outlined), selectedIcon: const Icon(Icons.map_rounded), label: l.tabMap),
            NavigationDestination(
                icon: Badge(isLabelVisible: unread > 0, label: Text('$unread', semanticsLabel: l.unreadCount(unread)), child: const Icon(Icons.event_note_outlined)),
                selectedIcon: const Icon(Icons.event_note_rounded), label: l.tabMyEvents),
            NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: l.tabProfile),
          ],
        ),
      ),
    );
  }
}
