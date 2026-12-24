import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/account_button.dart';
import '../../auth/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_card.dart';
import '../../events/presentation/event_labels.dart';
import '../../events/presentation/providers.dart';
import '../../workspace/workspace.dart';
import 'providers.dart';

/// Every event of a club. A tab for its leaders, and a page for the faculty admin.
class ClubEventsScreen extends ConsumerStatefulWidget {
  const ClubEventsScreen({super.key, this.clubId});

  /// Set when opened as a page, from Admin or from an old link.
  final String? clubId;
  @override
  ConsumerState<ClubEventsScreen> createState() => _ClubEventsScreenState();
}

class _ClubEventsScreenState extends ConsumerState<ClubEventsScreen> {
  bool _past = false;

  @override
  void initState() {
    super.initState();
    final id = widget.clubId;
    // A leader has a whole workspace for this club, so the link opens that.
    if (id == null || !(ref.read(profileProvider).value?.leads(id) ?? false)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(workspaceProvider.notifier).open(Workspace(WorkspaceKind.club, id));
      context.go('/club');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, now = ref.watch(clockProvider), id = widget.clubId ?? ref.watch(workspaceProvider).clubId;
    if (id == null) return const Scaffold(body: LoadingState());
    final name = (ref.watch(clubsProvider).value ?? const <Club>[]).where((c) => c.id == id).firstOrNull?.name(context.lang) ?? l.club;
    bool over(Event e) => e.status == EventStatus.cancelled || e.hasEnded(now);
    return Scaffold(
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        widget.clubId == null ? TabHeader(leading: const AccountButton(), title: l.tabEvents, sub: name) : PageHeader(title: name),
        WordTabs(labels: [l.upcoming, l.past], selected: _past ? 1 : 0, onChanged: (i) => setState(() => _past = i == 1)),
        const SizedBox(height: Space.sm),
        Expanded(
          child: AsyncView(
            value: ref.watch(clubEventsProvider(id)), onRetry: () => ref.invalidate(clubEventsProvider(id)),
            builder: (all) {
              final list = all.where((e) => over(e) == _past).toList()..sort((a, b) => _past ? b.startsAt.compareTo(a.startsAt) : a.startsAt.compareTo(b.startsAt));
              return RefreshList(
                onRefresh: () => ref.refresh(clubEventsProvider(id).future),
                children: [
                  if (list.isEmpty) Padding(padding: const EdgeInsets.only(top: Space.huge), child: EmptyState(icon: Icons.event_outlined, title: _past ? l.noPast : l.noClubEvents, body: _past ? null : l.noClubEventsBody)),
                  for (final e in list) EventCard(e, showDate: true, quiet: l.registeredCount(e.registeredCount), tag: e.isLive(now) ? StatusTag(l.happeningNow, tone: Tone.accent) : statusTag(l, e.status), onTap: () => context.push('/organizer/event/${e.id}')),
                ],
              );
            },
          ),
        ),
      ]),
      bottomNavigationBar: BottomAction(child: FilledButton(onPressed: () => context.push('/organizer/new?club=$id'), child: Text(l.createEvent))),
    );
  }
}
