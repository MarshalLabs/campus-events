import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/account_button.dart';
import '../../auth/presentation/providers.dart';
import '../../events/presentation/event_card.dart';
import '../../events/presentation/providers.dart';
import '../../external_events/domain/external_event.dart';
import '../../external_events/presentation/external_card.dart';
import '../../external_events/presentation/providers.dart';

/// Published events the admin is responsible for, and the outside listings.
class AdminEventsScreen extends ConsumerStatefulWidget {
  const AdminEventsScreen({super.key});
  @override
  ConsumerState<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends ConsumerState<AdminEventsScreen> {
  bool _outside = false;
  @override
  Widget build(BuildContext context) {
    final l = context.l, p = ref.watch(profileProvider).value;
    final outside = externalSearchProvider(const ExternalFilter());
    return Scaffold(
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TabHeader(leading: const AccountButton(), title: l.tabEvents, action: CircleAction(icon: GateIcon.plus, tooltip: l.addOutside, onPressed: () => context.push('/external-form'))),
        WordTabs(labels: [l.onCampus, l.outsideAsu], selected: _outside ? 1 : 0, onChanged: (i) => setState(() => _outside = i == 1)),
        const SizedBox(height: Space.sm),
        Expanded(
          child: _outside
              ? AsyncView(
                  value: ref.watch(outside), onRetry: () => ref.invalidate(outside),
                  builder: (list) => RefreshList(onRefresh: () => ref.refresh(outside.future), children: [
                    if (list.isEmpty) EmptyState(icon: Icons.travel_explore_rounded, title: l.noOutsideAdmin, action: OutlinedButton(onPressed: () => context.push('/external-form'), child: Text(l.addOutside))),
                    for (final e in list) ExternalCard(e, onTap: () => context.push('/admin/external/${e.id}')),
                  ]),
                )
              : AsyncView(
                  value: ref.watch(upcomingEventsProvider), onRetry: () => ref.invalidate(upcomingEventsProvider),
                  builder: (all) {
                    final list = all.where((e) => p?.canManage(e.club.facultyId) ?? false).toList();
                    return RefreshList(onRefresh: () => ref.refresh(upcomingEventsProvider.future), children: [
                      if (list.isEmpty) EmptyState(icon: Icons.event_outlined, title: l.noEvents, body: l.noEventsBody),
                      for (final e in list) EventCard(e, showDate: true, quiet: '${e.club.name(context.lang)}${context.comma}${l.registeredCount(e.registeredCount)}', onTap: () => context.push('/organizer/event/${e.id}')),
                    ]);
                  },
                ),
        ),
      ]),
    );
  }
}
