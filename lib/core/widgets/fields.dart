import 'package:material_ui/material_ui.dart';

import '../format/dates.dart';
import '../theme/tokens.dart';
import 'ui.dart';

/// A text field with the form's spacing and a required check.
class FormText extends StatelessWidget {
  const FormText({super.key, required this.controller, required this.label, this.required = true, this.help, this.lines = 1, this.max, this.type, this.validator, this.ltrText = false, this.dir, this.enabled = true});
  final TextEditingController controller;
  final String label;
  final bool required, ltrText, enabled;
  final String? help;
  final int lines;
  final int? max;
  final TextInputType? type;

  /// For text in one fixed language, whatever the app's language is.
  final TextDirection? dir;
  final String? Function(String)? validator;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Space.lg),
        child: TextFormField(
          controller: controller, enabled: enabled, minLines: lines, maxLines: lines == 1 ? 1 : lines + 4, maxLength: max, keyboardType: type ?? (lines > 1 ? TextInputType.multiline : null),
          textDirection: ltrText ? TextDirection.ltr : dir, autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(labelText: required ? label : context.l.optionalLabel(label), helperText: help, counterText: '', alignLabelWithHint: lines > 1),
          validator: (v) {
            final t = (v ?? '').trim();
            if (t.isEmpty) return required ? context.l.requiredField : null;
            return validator?.call(t);
          },
        ),
      );
}

/// The chosen value in a closed dropdown: one line, or the whole text when the text is large.
List<Widget> chosenTexts(BuildContext context, Iterable<String> names) => [
      for (final n in names) Align(alignment: AlignmentDirectional.centerStart, child: Text(n, maxLines: context.largeText ? null : 1, overflow: context.largeText ? null : TextOverflow.ellipsis)),
    ];

class FormChoice<T> extends StatelessWidget {
  const FormChoice({super.key, required this.label, required this.value, required this.items, required this.onChanged, this.required = true});
  final String label;
  final T? value;
  final List<(T, String)> items;
  final ValueChanged<T?>? onChanged;
  final bool required;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Space.lg),
        child: DropdownButtonFormField<T>(
          isExpanded: true, itemHeight: null, isDense: !context.largeText, selectedItemBuilder: (context) => chosenTexts(context, [if (!required) context.l.none, for (final i in items) i.$2]), style: context.text.bodyLarge, initialValue: items.any((i) => i.$1 == value) ? value : null, onChanged: onChanged, autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(labelText: required ? label : context.l.optionalLabel(label)),
          items: [if (!required) DropdownMenuItem<T>(child: Text(context.l.none)), for (final i in items) DropdownMenuItem(value: i.$1, child: Padding(padding: const EdgeInsets.symmetric(vertical: Space.sm), child: Text(i.$2)))],
          validator: (v) => required && v == null ? context.l.requiredField : null,
        ),
      );
}

/// Date and time in Amman, whatever the phone's time zone is.
class FormMoment extends StatelessWidget {
  const FormMoment({super.key, required this.label, required this.value, required this.onChanged, this.error, this.near});
  final String label;

  /// [near] is where the picker opens when nothing is chosen yet: the end of an event is close to its start.
  final DateTime? value, near;
  final ValueChanged<DateTime> onChanged;
  final String? error;

  Future<void> _pick(BuildContext context) async {
    final now = Dates.amman(DateTime.now()), at = Dates.amman(value ?? near?.add(const Duration(hours: 1)) ?? DateTime.now().add(const Duration(days: 1)));
    final first = DateTime(now.year, now.month, now.day), start = DateTime(at.year, at.month, at.day);
    final day = await showDatePicker(context: context, initialDate: start, firstDate: start.isBefore(first) ? start : first, lastDate: DateTime(now.year + 2));
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(context: context, initialTime: value == null && near == null ? const TimeOfDay(hour: 10, minute: 0) : TimeOfDay(hour: at.hour, minute: at.minute));
    if (time == null) return;
    onChanged(Dates.fromAmman(day.year, day.month, day.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Space.lg),
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: () => _pick(context), borderRadius: Corner.medium,
            child: InputDecorator(
              isEmpty: value == null, decoration: InputDecoration(labelText: label, errorText: error, suffixIcon: const Icon(Icons.event_rounded)),
              child: value == null ? null : Text('${context.dates.fullDate(value!)}${context.comma}${context.dates.time(value!)}'),
            ),
          ),
        ),
      );
}

String? httpsError(BuildContext context, String v) {
  final u = Uri.tryParse(v);
  return u != null && u.scheme == 'https' && u.host.contains('.') ? null : context.l.httpsNeeded(ltr('https://'));
}
