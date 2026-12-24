import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/providers.dart';
import '../../check_in/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_labels.dart';
import '../../events/presentation/providers.dart';
import '../../admin/presentation/approve_sheet.dart';
import 'providers.dart';

class ManageEventScreen extends ConsumerWidget {
  const ManageEventScreen({super.key, required this.id});
  final String id;

  void _reload(WidgetRef ref, Event e) {
    ref.invalidate(eventProvider(id));
    ref.invalidate(clubEventsProvider(e.club.id));
    ref.invalidate(upcomingEventsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, d = context.dates, now = ref.watch(clockProvider);
    final admin = ref.watch(profileProvider).value;
    final e = ref.watch(eventProvider(id)).value;
    final door = e != null && e.status == EventStatus.published && !now.isAfter(e.checkInClosesAt);
    return Scaffold(
      body: Column(children: [
        PageHeader(title: l.manageEvent),
        Expanded(
          child: AsyncView(
            value: ref.watch(eventProvider(id)), onRetry: () => ref.invalidate(eventProvider(id)),
            builder: (e) {
              final live = e.status == EventStatus.published, editable = e.status != EventStatus.cancelled && e.status != EventStatus.completed && !e.hasEnded(now);
              final canApprove = admin?.canManage(e.club.facultyId) ?? false, joined = live || e.status == EventStatus.completed || e.status == EventStatus.cancelled;
              final came = live || e.status == EventStatus.completed ? ref.watch(checkInCountProvider(id)).value : null;
              return RefreshList(
                onRefresh: () => ref.refresh(eventProvider(id).future),
                children: [
                  Flex(
                    direction: context.largeText ? Axis.vertical : Axis.horizontal, mainAxisSize: MainAxisSize.min, crossAxisAlignment: context.largeText ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                    children: [
                      EventArt.of(e, width: 84, height: 104),
                      const SizedBox(width: Space.lg, height: Space.md),
                      Flexible(
                        child: Apart(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Semantics(header: true, headingLevel: 1, container: true, child: Text(e.title(context.lang), style: context.text.headlineMedium!.copyWith(fontSize: 26))),
                          Text('${d.date(e.startsAt)}${context.comma}${d.range(e.startsAt, e.endsAt)}', style: context.text.bodyMedium),
                          if (e.placeName(context.lang).isNotEmpty) Text(e.placeName(context.lang), style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
                          Padding(padding: const EdgeInsets.only(top: Space.xs), child: e.isLive(now) ? StatusTag(l.happeningNow, tone: Tone.accent) : statusTag(l, e.status)),
                        ])),
                      ),
                    ],
                  ),
                  if (e.status == EventStatus.rejected && e.rejectionReason != null) Padding(padding: const EdgeInsets.only(top: Space.lg), child: Notice(l.rejectedBecause(e.rejectionReason!), tone: Tone.danger)),
                  if (e.status == EventStatus.pending) Padding(padding: const EdgeInsets.only(top: Space.lg), child: Notice(l.waitingForAdmin, icon: Icons.hourglass_empty_rounded, tone: Tone.warning)),
                  const SizedBox(height: Space.lg),
                  _Numbers([
                    if (joined) ('${e.registeredCount}', l.registeredWord),
                    if (came != null) ('$came', l.attendedWord),
                    if (!e.usesGoogleForm) (e.capacity == null ? l.unlimited : '${e.capacity}', l.seatsWord),
                    (e.points == null ? l.notSetYet : '${e.points}', l.points),
                  ]),
                  const SizedBox(height: Space.md),
                  if (joined) ...[
                    LinkRow(icon: GateIcon.people, label: l.attendanceList, onTap: () => context.push('/organizer/event/$id/roster')),
                    LinkRow(icon: Icons.campaign_outlined, label: l.channel, onTap: () => context.push('/event/$id/channel')),
                  ],
                  if (editable) LinkRow(icon: Icons.edit_outlined, label: l.editEvent, onTap: () => context.push('/organizer/event/$id/edit')),
                  if (live) LinkRow(icon: Icons.visibility_outlined, label: l.viewAsStudent, onTap: () => context.push('/event/$id')),
                  if (canApprove && e.status == EventStatus.pending) LinkRow(icon: GateIcon.review, label: l.review, onTap: () => context.push('/admin/event/$id')),
                  if (canApprove && live && now.isBefore(e.checkInOpensAt))
                    LinkRow(icon: Icons.star_outline_rounded, label: l.changePoints, sub: l.pointsLockNote, onTap: () async {
                      if (await showPointsSheet(context, e) ?? false) _reload(ref, e);
                    }),
                  if (editable && live)
                    Padding(
                      padding: const EdgeInsets.only(top: Space.xxl),
                      child: BusyButton(
                        label: l.cancelEvent, outlined: true, danger: true,
                        onPressed: () async {
                          if (!await confirm(context, title: l.cancelEventTitle, body: l.cancelEventBody(e.registeredCount), yes: l.cancelEvent, danger: true)) return;
                          await ref.read(organizerRepositoryProvider).cancel(id);
                          _reload(ref, e);
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ]),
      bottomNavigationBar: door
          ? BottomAction(note: l.checkInHours(d.range(e.checkInOpensAt, e.checkInClosesAt)), child: FilledButton.icon(key: const Key('start-check-in'), onPressed: () => context.push('/organizer/event/$id/check-in'), icon: const LineIcon(GateIcon.scan), label: Text(l.startCheckIn)))
          : null,
    );
  }
}

/// The few numbers of an event, large, with a word under each.
class _Numbers extends StatelessWidget {
  const _Numbers(this.items);
  final List<(String, String)> items;
  @override
  Widget build(BuildContext context) => Panel(
        child: Wrap(spacing: Space.xl, runSpacing: Space.md, children: [
          for (final (n, word) in items) MergeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(n, style: context.text.headlineMedium), Text(word, style: context.text.bodySmall!.copyWith(color: context.colors.muted))])),
        ]),
      );
}
