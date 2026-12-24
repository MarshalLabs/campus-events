import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/account_button.dart';
import '../../auth/presentation/providers.dart';
import '../../check_in/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_card.dart';
import '../../events/presentation/event_labels.dart';
import '../../workspace/workspace.dart';
import 'providers.dart';

/// What a club leader needs now: the event at the door, then what is stuck.
class ClubTodayScreen extends ConsumerWidget {
  const ClubTodayScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, now = ref.watch(clockProvider), w = ref.watch(workspaceProvider), id = w.clubId, p = ref.watch(profileProvider).value;
    if (id == null) return const Scaffold(body: LoadingState()); // Between two workspaces, for one frame.
    final role = p?.clubs.where((c) => c.clubId == id).firstOrNull?.role;
    return Scaffold(
      body: Column(children: [
        TabHeader(
          leading: const AccountButton(), title: workspaceName(context, ref, w), sub: [p?.fullName?.split(' ').first, if (role != null) role == 'president' ? l.president : l.deputy].nonNulls.join(context.comma),
          action: CircleAction(icon: GateIcon.plus, tooltip: l.createEvent, onPressed: () => context.push('/organizer/new?club=$id')),
        ),
        Expanded(
          child: AsyncView(
            value: ref.watch(clubEventsProvider(id)), onRetry: () => ref.invalidate(clubEventsProvider(id)),
            builder: (all) {
              final open = all.where((e) => e.status == EventStatus.published && (!e.hasEnded(now) || e.checkInIsOpen(now))).toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));
              final main = open.where((e) => e.checkInIsOpen(now)).firstOrNull ?? open.firstOrNull;
              final stuck = all.where((e) => !e.hasEnded(now) && const [EventStatus.rejected, EventStatus.draft, EventStatus.pending].contains(e.status)).toList()
                ..sort((a, b) => a.status == b.status ? a.startsAt.compareTo(b.startsAt) : _urgency(a.status).compareTo(_urgency(b.status)));
              final next = open.where((e) => e.id != main?.id).take(3).toList();
              return RefreshList(
                padding: const EdgeInsets.only(bottom: Space.huge), onRefresh: () => ref.refresh(clubEventsProvider(id).future),
                children: [
                  if (main != null) _Door(main, now: now) else Padding(padding: const EdgeInsets.only(top: Space.lg), child: EmptyState(icon: Icons.event_outlined, title: l.noEventNow, action: FilledButton(onPressed: () => context.push('/organizer/new?club=$id'), child: Text(l.createEvent)))),
                  Padding(
                    padding: Space.page,
                    child: Apart(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SectionTitle(l.needsAttention),
                      if (stuck.isEmpty) Text(l.nothingNeedsYou, style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
                      for (final e in stuck)
                        PictureRow(padding: const EdgeInsets.symmetric(vertical: 9), picture: EventArt.of(e), title: e.title(context.lang), quiet: _why(context, e, now), status: statusTag(l, e.status), onTap: () => context.push('/organizer/event/${e.id}')),
                      if (next.isNotEmpty) SectionTitle(l.otherToday),
                      for (final e in next) EventCard(e, showDate: true, quiet: l.registeredCount(e.registeredCount), tag: const SizedBox.shrink(), onTap: () => context.push('/organizer/event/${e.id}')),
                    ])),
                  ),
                ],
              );
            },
          ),
        ),
      ]),
    );
  }

  static int _urgency(EventStatus s) => switch (s) { EventStatus.rejected => 0, EventStatus.draft => 1, _ => 2 };

  static String _why(BuildContext context, Event e, DateTime now) {
    final l = context.l;
    return switch (e.status) {
      EventStatus.rejected => e.rejectionReason ?? l.statusRejected,
      EventStatus.draft => e.point == null ? l.missingPlace : l.notSentYet,
      _ => e.createdAt == null ? l.waitingReply : l.createdAgo(now.difference(e.createdAt!).inDays.clamp(0, 999)),
    };
  }
}

/// The club's own main card: how full the hall is, and the button for the door.
class _Door extends ConsumerWidget {
  const _Door(this.e, {required this.now});
  final Event e;
  final DateTime now;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, d = context.dates, live = e.isLive(now), open = e.checkInIsOpen(now), white = context.text.bodyMedium!.copyWith(color: AppColors.onNightMuted);
    final came = open ? ref.watch(checkInCountProvider(e.id)).value ?? 0 : null, // Who came out of those who registered. Before that, who registered out of the seats.
        total = open ? e.registeredCount : e.capacity ?? e.registeredCount, place = e.placeName(context.lang);
    final facts = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(open ? l.cameWord : l.registeredWord, style: context.text.titleLarge!.copyWith(fontSize: 20, color: AppColors.onNight)),
      if (place.isNotEmpty) Text(place, style: white),
      Text(live ? l.untilTime(d.time(e.endsAt)) : '${d.near(e.startsAt, now)}${context.comma}${d.time(e.startsAt)}', style: white),
    ]);
    final arch = ExcludeSemantics(child: ArchProgress(value: total == 0 ? 0 : ((came ?? e.registeredCount) / total).clamp(0, 1).toDouble(), label: '${came ?? e.registeredCount}', sub: total == 0 || (came == null && e.capacity == null) ? null : l.outOf(total)));
    return MainCard(
      child: InkWell(
        onTap: () => context.push('/organizer/event/${e.id}'),
        child: Padding(
        padding: const EdgeInsets.all(Space.edge),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (context.largeText) ...[
            if (live) Align(alignment: AlignmentDirectional.centerStart, child: StatusTag(l.happeningNow, tone: Tone.accent)),
            Semantics(header: true, headingLevel: 1, child: Text(e.title(context.lang), style: context.text.headlineMedium!.copyWith(color: AppColors.onNight))),
          ] else
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Semantics(header: true, headingLevel: 1, child: Text(e.title(context.lang), style: context.text.headlineMedium!.copyWith(fontSize: 26, color: AppColors.onNight)))),
              const SizedBox(width: Space.md),
              StatusTag(live ? l.happeningNow : l.nextUp, tone: live ? Tone.accent : Tone.plain),
            ]),
          const SizedBox(height: Space.lg),
          Semantics(
            label: open ? l.checkedInCount(came!) : l.registeredCount(e.registeredCount), container: true,
            child: context.largeText
                ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [arch, const SizedBox(height: Space.md), facts])
                : Row(children: [arch, const SizedBox(width: Space.edge), Expanded(child: facts)]),
          ),
          const SizedBox(height: Space.lg),
          open
              ? CardButton(key: const Key('start-check-in'), label: l.startCheckIn, icon: GateIcon.scan, onPressed: () => context.push('/organizer/event/${e.id}/check-in'))
              : CardButton(label: l.manageEvent, onPressed: () => context.push('/organizer/event/${e.id}')),
        ]),
        ),
      ),
    );
  }
}
