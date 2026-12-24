import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/providers.dart';
import '../domain/absence.dart';
import 'providers.dart';

class AbsenceScreen extends ConsumerWidget {
  const AbsenceScreen({super.key, required this.eventId});
  final String eventId;

  Future<void> _edit(BuildContext context, WidgetRef ref, [AbsenceForm? form]) async {
    final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _LectureSheet(eventId: eventId, form: form));
    if (saved ?? false) ref.invalidate(absenceFormsProvider(eventId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, d = context.dates;
    return PlainPage(
      title: l.absenceDetails,
      body: AsyncView<Event>(
        value: ref.watch(eventProvider(eventId)), onRetry: () => ref.invalidate(eventProvider(eventId)),
        builder: (e) => !e.excusesAbsence
            ? EmptyState(icon: Icons.description_outlined, title: l.absenceNotAvailable)
            : AsyncView<List<AbsenceForm>>(
                value: ref.watch(absenceFormsProvider(eventId)), onRetry: () => ref.invalidate(absenceFormsProvider(eventId)),
                builder: (forms) => RefreshList(
                  onRefresh: () => ref.refresh(absenceFormsProvider(eventId).future),
                  children: [
                    Notice(l.absenceNote, tone: Tone.warning),
                    if (forms.isEmpty) Padding(padding: const EdgeInsets.only(top: Space.xl), child: EmptyState(icon: Icons.school_outlined, title: l.noLectures, body: l.noLecturesBody)),
                    for (final f in forms) ...[
                      const SizedBox(height: Space.lg),
                      Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        // The order of the paper form.
                        FormLine(label: l.formReason, value: '${e.title(context.lang)} – ${e.club.name(context.lang)}'),
                        FormLine(label: l.formDate, value: '${ltr(d.numeric(e.startsAt))}${context.comma}${d.range(e.startsAt, e.endsAt)}'),
                        FormLine(label: l.courseName, value: f.courseName),
                        FormLine(label: l.courseNumber, value: ltr(f.courseNumber)),
                        FormLine(label: l.doctorName, value: f.doctorName),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, title: Text(l.formSubmitted), subtitle: Text(l.formSubmittedNote), value: f.isSubmitted,
                          onChanged: (v) async {
                            try {
                              await ref.read(absenceRepositoryProvider).setSubmitted(f.id!, v!);
                              ref.invalidate(absenceFormsProvider(eventId));
                            } catch (e) {
                              if (context.mounted) context.sayError(e);
                            }
                          },
                        ),
                        Wrap(alignment: WrapAlignment.end, children: [
                          TextButton(onPressed: () => _edit(context, ref, f), child: Text(l.edit)),
                          TextButton(
                            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
                            onPressed: () async {
                              if (!await confirm(context, title: l.deleteLectureTitle, yes: l.delete, danger: true)) return;
                              try {
                                await ref.read(absenceRepositoryProvider).delete(f.id!);
                                ref.invalidate(absenceFormsProvider(eventId));
                              } catch (e) {
                                if (context.mounted) context.sayError(e);
                              }
                            },
                            child: Text(l.delete),
                          ),
                        ]),
                      ])),
                    ],
                    SectionTitle(l.nextSteps),
                    for (final (i, s) in [l.absenceStep1, l.absenceStep2, l.absenceStep3].indexed) Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: Text('${i + 1}. $s', style: context.text.bodyLarge)),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: BottomAction(child: FilledButton.icon(onPressed: () => _edit(context, ref), icon: const Icon(Icons.add_rounded), label: Text(l.addLecture))),
    );
  }
}

class _LectureSheet extends ConsumerStatefulWidget {
  const _LectureSheet({required this.eventId, this.form});
  final String eventId;
  final AbsenceForm? form;
  @override
  ConsumerState<_LectureSheet> createState() => _LectureSheetState();
}

class _LectureSheetState extends ConsumerState<_LectureSheet> {
  final _key = GlobalKey<FormState>();
  late final _course = TextEditingController(text: widget.form?.courseName), _number = TextEditingController(text: widget.form?.courseNumber), _doctor = TextEditingController(text: widget.form?.doctorName);
  @override
  void dispose() {
    for (final c in [_course, _number, _doctor]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    Widget field(TextEditingController c, String label, int max) => Padding(
        padding: const EdgeInsets.only(top: Space.lg),
        child: TextFormField(controller: c, maxLength: max, decoration: InputDecoration(labelText: label, counterText: ''), validator: (v) => (v ?? '').trim().isEmpty ? l.requiredField : null));
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.edge + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _key,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.form == null ? l.addLecture : l.edit, style: context.text.titleLarge),
          field(_course, l.courseName, 120), field(_number, l.courseNumber, 30), field(_doctor, l.doctorName, 120),
          const SizedBox(height: Space.xl),
          BusyButton(
            label: l.save,
            onPressed: () async {
              if (!_key.currentState!.validate()) return;
              await ref.read(absenceRepositoryProvider).save(widget.eventId, AbsenceForm(id: widget.form?.id, courseName: _course.text, courseNumber: _number.text, doctorName: _doctor.text));
              if (context.mounted) Navigator.pop(context, true);
            },
          ),
        ]),
      ),
    );
  }
}
