import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_labels.dart';
import '../../events/presentation/providers.dart';
import '../../external_events/domain/external_event.dart';
import '../../external_events/presentation/external_screen.dart';
import '../../external_events/presentation/providers.dart';
import 'approve_sheet.dart';
import 'providers.dart';

/// Two buttons: approve, or reject with a reason.
class _Decision extends StatelessWidget {
  const _Decision({required this.approve, required this.onApprove, required this.onReject});
  final String approve;
  final Future<void> Function() onApprove;
  final Future<void> Function(String reason) onReject;
  @override
  Widget build(BuildContext context) => BottomAction(
        child: Row(children: [
          Expanded(
            child: BusyButton(label: context.l.reject, outlined: true, danger: true, onPressed: () async {
              final reason = await askText(context, title: context.l.rejectTitle, label: context.l.reason, action: context.l.reject, help: context.l.rejectHelp);
              if (reason != null) await onReject(reason);
            }),
          ),
          const SizedBox(width: Space.sm),
          Expanded(child: BusyButton(label: approve, onPressed: onApprove)),
        ]),
      );
}

class ReviewEventScreen extends ConsumerWidget {
  const ReviewEventScreen({super.key, required this.id});
  final String id;

  void _done(BuildContext context, WidgetRef ref, String message) {
    ref.invalidate(waitingEventsProvider);
    ref.invalidate(eventProvider(id));
    ref.invalidate(upcomingEventsProvider);
    if (!context.mounted) return;
    context.say(message);
    context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, d = context.dates, value = ref.watch(eventProvider(id)), e = value.value;
    return Scaffold(
      appBar: AppBar(title: Text(l.review)),
      body: AsyncView(
        value: value, onRetry: () => ref.invalidate(eventProvider(id)),
        builder: (e) => ListView(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xxl), children: [
          Wrap(spacing: Space.sm, runSpacing: Space.xs, children: [statusTag(l, e.status), StatusTag(eventTypeLabel(l, e.type), icon: Icons.label_outline_rounded)]),
          const SizedBox(height: Space.sm),
          Text(e.titleAr, style: context.text.titleLarge, textDirection: TextDirection.rtl),
          Text(e.titleEn, style: context.text.titleMedium, textDirection: TextDirection.ltr),
          const SizedBox(height: Space.md),
          InfoLine(icon: Icons.groups_outlined, text: e.club.name(context.lang), sub: e.faculty?.name(context.lang)),
          InfoLine(icon: Icons.schedule_rounded, text: d.fullDate(e.startsAt), sub: d.range(e.startsAt, e.endsAt)),
          InfoLine(icon: Icons.place_outlined, text: e.placeName(context.lang).isEmpty ? l.notAvailable : e.placeName(context.lang)),
          InfoLine(icon: Icons.event_seat_outlined, text: e.usesGoogleForm ? ltr(e.registrationUrl!) : (e.capacity == null ? l.noSeatLimit : l.seatCount(e.capacity!)), sub: e.allowsWalkIns ? l.walkInsAllowed : null),
          if (e.checkInRadius != null) InfoLine(icon: Icons.my_location_rounded, text: l.checkDistance, sub: l.meters(e.checkInRadius!)),
          if (e.descriptionAr.isNotEmpty) ...[SectionTitle(l.descriptionAr), Text(e.descriptionAr, textDirection: TextDirection.rtl)],
          if (e.descriptionEn.isNotEmpty) ...[SectionTitle(l.descriptionEn), Text(e.descriptionEn, textDirection: TextDirection.ltr)],
          if (e.status == EventStatus.rejected && e.rejectionReason != null) Notice(l.rejectedBecause(e.rejectionReason!), tone: Tone.danger),
        ]),
      ),
      bottomNavigationBar: e == null || e.status != EventStatus.pending
          ? null
          : _Decision(
              approve: l.approve,
              onApprove: () async {
                if (await showPointsSheet(context, e) ?? false) {
                  if (context.mounted) _done(context, ref, l.eventPublished);
                }
              },
              onReject: (r) async {
                await ref.read(adminRepositoryProvider).reject(id, r);
                if (context.mounted) _done(context, ref, l.eventRejected);
              }),
    );
  }
}

class ReviewExternalScreen extends ConsumerWidget {
  const ReviewExternalScreen({super.key, required this.id});
  final String id;

  void _done(BuildContext context, WidgetRef ref, String message) {
    for (final p in [waitingExternalProvider, openReportsProvider, externalSearchProvider]) {
      ref.invalidate(p);
    }
    ref.invalidate(externalEventProvider(id));
    if (!context.mounted) return;
    context.say(message);
    context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, repo = ref.watch(externalRepositoryProvider), value = ref.watch(externalEventProvider(id)), e = value.value;
    final reports = (ref.watch(openReportsProvider).value ?? const <ExternalReport>[]).where((r) => r.eventId == id).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.review), actions: [if (e != null) IconButton(tooltip: l.edit, onPressed: () => context.push('/external-form?id=$id'), icon: const Icon(Icons.edit_outlined))]),
      body: AsyncView(
        value: value, onRetry: () => ref.invalidate(externalEventProvider(id)),
        builder: (e) => ListView(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xxl), children: [
          for (final r in reports) Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: Notice(l.reportedBecause(r.reason), icon: Icons.flag_outlined, tone: Tone.danger)),
          if (e.status == ExternalStatus.pending) Padding(padding: const EdgeInsets.only(bottom: Space.md), child: Notice(l.checkOrganizer, icon: Icons.fact_check_outlined, tone: Tone.warning)),
          OutlinedButton.icon(onPressed: () => openOfficialSite(context, e), icon: const Icon(Icons.open_in_new_rounded), label: Text(l.openOfficialSite)),
          const SizedBox(height: Space.lg),
          ExternalFacts(e),
        ]),
      ),
      bottomNavigationBar: switch (e?.status) {
        ExternalStatus.pending => _Decision(
            approve: l.approveAndPublish,
            onApprove: () async {
              if (!await confirm(context, title: l.approveOutsideTitle, body: l.checkOrganizer, yes: l.approveAndPublish)) return;
              await repo.review(id, approve: true);
              if (context.mounted) _done(context, ref, l.eventPublished);
            },
            onReject: (r) async {
              await repo.review(id, approve: false, reason: r);
              if (context.mounted) _done(context, ref, l.eventRejected);
            }),
        ExternalStatus.published => BottomAction(
            child: Row(children: [
              if (reports.isNotEmpty) ...[
                Expanded(child: BusyButton(label: l.keepListing, outlined: true, onPressed: () async {
                  await repo.resolveReports(id);
                  if (context.mounted) _done(context, ref, l.reportClosed);
                })),
                const SizedBox(width: Space.sm),
              ],
              Expanded(child: BusyButton(label: l.removeListing, danger: true, onPressed: () async {
                if (!await confirm(context, title: l.removeListingTitle, yes: l.removeListing, danger: true)) return;
                await repo.remove(id);
                if (context.mounted) _done(context, ref, l.listingRemoved);
              })),
            ]),
          ),
        _ => null,
      },
    );
  }
}
