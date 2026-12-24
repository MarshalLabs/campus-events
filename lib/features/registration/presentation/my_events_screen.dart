import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../channels/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_card.dart';
import '../../external_events/presentation/external_card.dart';
import '../../external_events/presentation/providers.dart';
import '../domain/registration.dart';
import 'providers.dart';

class MyEventsScreen extends ConsumerStatefulWidget {
  const MyEventsScreen({super.key});
  @override
  ConsumerState<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends ConsumerState<MyEventsScreen> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final l = context.l, now = ref.watch(clockProvider), unread = ref.watch(unreadProvider).value ?? const {};
    final saved = ref.watch(savedExternalProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l.tabMyEvents)),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal, padding: Space.page,
          child: Row(children: [
            for (final (i, t) in [l.upcoming, l.past, l.waitlisted].indexed) Padding(padding: const EdgeInsetsDirectional.only(end: Space.sm), child: ChoiceChip(label: Text(t), selected: _tab == i, onSelected: (_) => setState(() => _tab = i))),
          ]),
        ),
        Expanded(
          child: AsyncView(
            value: ref.watch(myEventsProvider), onRetry: () => ref.invalidate(myEventsProvider),
            builder: (all) {
              bool past(MyEvent m) => m.event.hasEnded(now) || m.event.status == EventStatus.cancelled;
              final list = all.where((m) => switch (_tab) { 0 => !past(m) && m.status != RegistrationStatus.waitlisted, 1 => past(m), _ => !past(m) && m.status == RegistrationStatus.waitlisted }).toList()
                ..sort((a, b) => a.event.startsAt.compareTo(b.event.startsAt));
              final outside = _tab == 2 ? const [] : saved.where((e) => e.hasEnded(now) == (_tab == 1)).toList();
              return RefreshList(
                onRefresh: () async {
                  ref.invalidate(savedExternalProvider);
                  ref.invalidate(unreadProvider);
                  ref.invalidate(myEventsProvider);
                  await ref.read(myEventsProvider.future);
                },
                children: [
                  if (list.isEmpty && outside.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: Space.huge),
                      child: EmptyState(icon: Icons.event_note_outlined, title: [l.noUpcoming, l.noPast, l.noWaitlisted][_tab], body: _tab == 0 ? l.noUpcomingBody : null,
                          action: _tab == 0 ? FilledButton(onPressed: () => context.go('/home'), child: Text(l.browseEvents)) : null),
                    ),
                  for (final m in _tab == 1 ? list.reversed : list)
                    EventCard(m.event, showDate: true,
                        tag: m.attended
                            ? StatusTag(l.attended, icon: Icons.check_circle_rounded, tone: Tone.success)
                            : m.event.status == EventStatus.cancelled
                                ? StatusTag(l.statusCancelled, icon: Icons.cancel_outlined, tone: Tone.danger)
                                : (unread[m.event.id] ?? 0) > 0
                                    ? StatusTag(l.unreadCount(unread[m.event.id]!), icon: Icons.campaign_outlined, tone: Tone.accent)
                                    : null),
                  if (outside.isNotEmpty) SectionTitle(l.savedOutside),
                  for (final e in outside) ExternalCard(e),
                ],
              );
            },
          ),
        ),
      ]),
    );
  }
}
