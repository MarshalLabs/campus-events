import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../admin/presentation/providers.dart';
import '../../auth/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/providers.dart';
import '../domain/organizer.dart';
import 'providers.dart';

class RosterScreen extends ConsumerWidget {
  const RosterScreen({super.key, required this.eventId});
  final String eventId;

  Future<void> _reverse(BuildContext context, WidgetRef ref, Attendee a) async {
    final l = context.l;
    final reason = await askText(context, title: l.reversePointsTitle(a.name), label: l.reason, action: l.reversePoints);
    if (reason == null) return;
    try {
      await ref.read(adminRepositoryProvider).reversePoints(a.attendanceId!, reason);
      if (context.mounted) context.say(l.pointsReversedDone);
    } catch (e) {
      if (context.mounted) context.sayError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, event = ref.watch(eventProvider(eventId)).value, rows = ref.watch(rosterProvider(eventId));
    final canReverse = event != null && (ref.watch(profileProvider).value?.canManage(event.club.facultyId) ?? false);
    final name = 'attendance-${event == null ? '' : context.dates.numeric(event.startsAt).split('/').reversed.join('-')}';
    return Scaffold(
      appBar: AppBar(title: Text(l.registrationsAndAttendance)),
      body: AsyncView(
        value: rows, onRetry: () => ref.invalidate(rosterProvider(eventId)),
        builder: (list) {
          final came = list.where((a) => a.checkedInAt != null).length;
          return RefreshList(
            onRefresh: () => ref.refresh(rosterProvider(eventId).future),
            children: [
              Text(l.attendedOf(came, list.where((a) => a.status != 'waitlisted' || a.checkedInAt != null).length), style: context.text.titleLarge),
              const SizedBox(height: Space.xs),
              Text(l.rosterPrivacy, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
              const SizedBox(height: Space.md),
              if (list.isEmpty) EmptyState(icon: Icons.people_outline_rounded, title: l.noRegistrations),
              for (final a in list) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero, title: Text(a.name),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(ltr(a.studentNumber)),
                    const SizedBox(height: Space.xs),
                    a.checkedInAt != null
                        ? StatusTag('${a.isManual ? l.manualCheckInTag : l.attended} · ${context.dates.time(a.checkedInAt!)}', icon: Icons.check_circle_outline_rounded, tone: Tone.success)
                        : StatusTag(a.status == 'waitlisted' ? l.waitlisted : l.registered, icon: a.status == 'waitlisted' ? Icons.hourglass_empty_rounded : Icons.how_to_reg_outlined),
                    if (a.reason != null) Text(l.reasonGiven(a.reason!)),
                  ]),
                  trailing: canReverse && a.attendanceId != null ? IconButton(tooltip: l.reversePoints, onPressed: () => _reverse(context, ref, a), icon: const Icon(Icons.undo_rounded)) : null,
                ),
                const Divider(),
              ],
            ],
          );
        },
      ),
      bottomNavigationBar: event == null || !(rows.value?.isNotEmpty ?? false)
          ? null
          : BottomAction(
              note: l.exportNote,
              child: Row(children: [
                Expanded(child: BusyButton(label: l.exportCsv, outlined: true, icon: Icons.table_chart_outlined, onPressed: () => _csv(context, ref, name, rows.value!))),
                const SizedBox(width: Space.sm),
                Expanded(child: BusyButton(label: l.printPdf, icon: Icons.print_outlined, onPressed: () => _pdf(ref, name, event, rows.value!))),
              ]),
            ),
    );
  }

  Future<void> _csv(BuildContext context, WidgetRef ref, String name, List<Attendee> rows) {
    final d = context.dates, l = context.l;
    return ref.read(fileOutputProvider).shareCsv('$name.csv', attendanceCsv(rows, header: [l.fullName, l.studentNumber, l.checkInTime], time: (t) => '${d.numeric(t)} ${d.time(t)}'));
  }

  Future<void> _pdf(WidgetRef ref, String name, Event event, List<Attendee> rows) async {
    final bytes = await ref.read(attendancePdfProvider)(event, rows);
    await ref.read(fileOutputProvider).printPdf('$name.pdf', bytes);
  }
}
