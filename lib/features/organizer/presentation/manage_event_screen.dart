import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/providers.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(l.manageEvent)),
      body: AsyncView(
        value: ref.watch(eventProvider(id)), onRetry: () => ref.invalidate(eventProvider(id)),
        builder: (e) {
          final live = e.status == EventStatus.published, editable = e.status != EventStatus.cancelled && e.status != EventStatus.completed && !e.hasEnded(now);
          final canApprove = admin?.canManage(e.club.facultyId) ?? false;
          Widget row(IconData i, String t, String path, {String? sub}) => ListTile(leading: Icon(i), title: Text(t), subtitle: sub == null ? null : Text(sub), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => context.push(path));
          return RefreshList(
            onRefresh: () => ref.refresh(eventProvider(id).future),
            children: [
              Align(alignment: AlignmentDirectional.centerStart, child: statusTag(l, e.status)),
              const SizedBox(height: Space.sm),
              Text(e.title(context.lang), style: context.text.headlineSmall),
              Text('${d.fullDate(e.startsAt)}\n${d.range(e.startsAt, e.endsAt)}', style: context.text.bodyLarge),
              if (e.placeName(context.lang).isNotEmpty) Text(e.placeName(context.lang), style: context.text.bodyLarge),
              const SizedBox(height: Space.sm),
              Text([e.points == null ? l.pointsNotSet : l.pointsCount(e.points!), l.registeredCount(e.registeredCount)].join(' · '), style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
              if (e.status == EventStatus.rejected && e.rejectionReason != null) Padding(padding: const EdgeInsets.only(top: Space.md), child: Notice(l.rejectedBecause(e.rejectionReason!), tone: Tone.danger)),
              if (e.status == EventStatus.pending) Padding(padding: const EdgeInsets.only(top: Space.md), child: Notice(l.waitingForAdmin, icon: Icons.hourglass_empty_rounded, tone: Tone.warning)),
              const SizedBox(height: Space.lg),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  if (live && !now.isAfter(e.checkInClosesAt)) row(Icons.qr_code_2_rounded, l.liveCheckIn, '/organizer/event/$id/check-in', sub: l.checkInHours(d.range(e.checkInOpensAt, e.checkInClosesAt))),
                  if (live || e.status == EventStatus.completed || e.status == EventStatus.cancelled) ...[
                    row(Icons.list_alt_rounded, l.registrationsAndAttendance, '/organizer/event/$id/roster'),
                    row(Icons.campaign_outlined, l.channel, '/event/$id/channel'),
                  ],
                  if (editable) row(Icons.edit_outlined, l.editEvent, '/organizer/event/$id/edit'),
                  if (live) row(Icons.visibility_outlined, l.viewAsStudent, '/event/$id'),
                  if (canApprove && e.status == EventStatus.pending) row(Icons.fact_check_outlined, l.review, '/admin/event/$id'),
                  if (canApprove && live && now.isBefore(e.checkInOpensAt))
                    ListTile(
                      leading: const Icon(Icons.star_outline_rounded), title: Text(l.changePoints), subtitle: Text(l.pointsLockNote),
                      onTap: () async {
                        if (await showPointsSheet(context, e) ?? false) _reload(ref, e);
                      },
                    ),
                ]),
              ),
              if (editable && live)
                Padding(
                  padding: const EdgeInsets.only(top: Space.xl),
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
    );
  }
}
