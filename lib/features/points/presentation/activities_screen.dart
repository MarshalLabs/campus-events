import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../domain/points.dart';
import 'providers.dart';

class ActivitiesScreen extends ConsumerWidget {
  const ActivitiesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(l.myActivities)),
      body: Column(children: [
        Expanded(
          child: AsyncView(
            value: ref.watch(activitiesProvider), onRetry: () => ref.invalidate(activitiesProvider),
            builder: (list) => RefreshList(
              onRefresh: () => ref.refresh(activitiesProvider.future),
              children: [
                Text(l.pointsCount(totalPoints(list)), style: context.text.displaySmall),
                Text(l.recordedInAppNote, style: context.text.bodyMedium!.copyWith(color: c.muted)),
                const SizedBox(height: Space.lg),
                if (list.isEmpty) EmptyState(icon: Icons.assignment_outlined, title: l.noActivities, body: l.noActivitiesBody),
                for (final a in list) Padding(padding: const EdgeInsets.only(bottom: Space.md), child: ActivitySheet(a)),
              ],
            ),
          ),
        ),
        const OfflineBanner(),
      ]),
    );
  }
}

/// One activity, laid out in the order of the university's paper form.
class ActivitySheet extends ConsumerWidget {
  const ActivitySheet(this.a, {super.key});
  final Activity a;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final done = a.submission != SubmissionStatus.notSubmitted;
    final s = ref.read(pointsSubmitterProvider);
    done ? await s.undo(a.attendanceId) : await s.submit(a.attendanceId);
    ref.invalidate(activitiesProvider);
    await ref.read(activitiesProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, e = a.event, d = context.dates, lang = context.lang, done = a.submission != SubmissionStatus.notSubmitted;
    final fields = [
      (l.formActivity, e.title(lang)), (l.formDate, ltr(d.numeric(e.startsAt))), (l.formTime, d.range(e.startsAt, e.endsAt)),
      (l.formClub, e.club.name(lang)), (l.formFaculty, e.faculty?.name(lang) ?? ''),
    ];
    return Panel(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        key: Key('activity-${a.attendanceId}'), shape: const Border(), tilePadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm), childrenPadding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
        title: Text(e.title(lang), style: context.text.titleMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: Space.sm),
          child: Wrap(spacing: Space.sm, runSpacing: Space.xs, children: [
            StatusTag(l.pointsCount(a.points), icon: Icons.star_outline_rounded),
            done ? StatusTag(l.submittedOnPaper, icon: Icons.task_alt_rounded, tone: Tone.success) : StatusTag(l.notSubmitted, icon: Icons.pending_actions_rounded, tone: Tone.warning),
            if (a.isReversed) StatusTag(l.pointsReversed, icon: Icons.undo_rounded, tone: Tone.danger),
          ]),
        ),
        children: [
          Align(alignment: AlignmentDirectional.centerStart, child: Text(l.copyToForm, style: context.text.bodySmall!.copyWith(color: context.colors.muted))),
          for (final f in fields) FormLine(label: f.$1, value: f.$2),
          const SizedBox(height: Space.md),
          InfoLine(icon: Icons.place_outlined, text: e.placeName(lang).isEmpty ? l.notAvailable : e.placeName(lang), sub: l.notOnForm),
          if (a.isReversed) Padding(padding: const EdgeInsets.only(bottom: Space.md), child: Notice(l.reversedBecause(a.reversalReason ?? ''), tone: Tone.danger)),
          OutlinedButton.icon(onPressed: () => copyText(context, fields.map((f) => '${f.$1}: ${f.$2}').join('\n')), icon: const Icon(Icons.copy_all_rounded), label: Text(l.copyAll)),
          const SizedBox(height: Space.sm),
          BusyButton(label: done ? l.undoSubmitted : l.markSubmitted, outlined: done, onPressed: () => _toggle(context, ref)),
          const SizedBox(height: Space.sm),
          Text(l.submittedNote, style: context.text.bodySmall!.copyWith(color: context.colors.muted), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
