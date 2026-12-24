import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../domain/points.dart';
import 'providers.dart';

/// One attended event, laid out in the order of the university's paper form.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key, required this.id});
  final String id;

  Future<void> _toggle(WidgetRef ref, Activity a) async {
    final s = ref.read(pointsSubmitterProvider);
    a.submission != SubmissionStatus.notSubmitted ? await s.undo(a.attendanceId) : await s.submit(a.attendanceId);
    ref.invalidate(activitiesProvider);
    await ref.read(activitiesProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.colors, d = context.dates, lang = context.lang, value = ref.watch(activitiesProvider);
    final a = value.value?.where((a) => a.attendanceId == id).firstOrNull, done = a != null && a.submission != SubmissionStatus.notSubmitted;
    final e = a?.event;
    final fields = e == null ? const <(String, String)>[] : [
      (l.formActivity, e.title(lang)), (l.formDate, ltr(d.numeric(e.startsAt))), (l.formTime, d.range(e.startsAt, e.endsAt)),
      (l.formClub, e.club.name(lang)), (l.formFaculty, e.faculty?.name(lang) ?? ''),
    ];
    return Scaffold(
      body: Column(children: [
        PageHeader(title: l.paperForm),
        Expanded(
          child: AsyncView(
            value: value, onRetry: () => ref.invalidate(activitiesProvider),
            builder: (_) => a == null
                ? EmptyState(icon: Icons.assignment_outlined, title: l.notAvailable)
                : ListView(padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.xl), children: [
                    PictureRow(
                      padding: const EdgeInsets.only(bottom: Space.md), picture: EventArt.of(e!), title: e.title(lang), line: '${l.pointsCount(a.points)}${context.comma}${l.recordedInApp}',
                      status: a.isReversed ? StatusTag(l.pointsReversed, tone: Tone.danger) : done ? StatusTag(l.handedIn, tone: Tone.success) : StatusTag(l.notHandedIn, tone: Tone.warning),
                    ),
                    if (a.isReversed) Padding(padding: const EdgeInsets.only(bottom: Space.md), child: Notice(l.reversedBecause(a.reversalReason ?? ''), tone: Tone.danger)),
                    Text(l.copyToForm, style: context.text.bodyMedium!.copyWith(color: c.muted)),
                    for (final f in fields) FormLine(label: f.$1, value: f.$2),
                    if (e.placeName(lang).isNotEmpty) InfoLine(icon: Icons.place_outlined, text: e.placeName(lang), sub: l.notOnForm),
                    const SizedBox(height: Space.md),
                    OutlinedButton.icon(onPressed: () => copyText(context, fields.map((f) => '${f.$1}: ${f.$2}').join('\n')), icon: const Icon(Icons.copy_all_rounded), label: Text(l.copyAll)),
                  ]),
          ),
        ),
        const OfflineBanner(),
      ]),
      bottomNavigationBar: a == null ? null : BottomAction(note: l.submittedNote, child: BusyButton(label: done ? l.undoSubmitted : l.markSubmitted, outlined: done, onPressed: () => _toggle(ref, a))),
    );
  }
}
