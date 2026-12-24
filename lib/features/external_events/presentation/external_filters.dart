import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../domain/external_event.dart';
import 'external_labels.dart';

class ExternalFilterBar extends StatelessWidget {
  const ExternalFilterBar({super.key, required this.filter, required this.onChanged});
  final ExternalFilter filter;
  final ValueChanged<ExternalFilter> onChanged;
  @override
  Widget build(BuildContext context) {
    final l = context.l, f = filter;
    ExternalFilter next({ExternalType? Function()? type, ExternalField? Function()? field, bool? Function()? free, bool? Function()? online}) =>
        ExternalFilter(query: f.query, type: type == null ? f.type : type(), field: field == null ? f.field : field(), free: free == null ? f.free : free(), online: online == null ? f.online : online());
    Widget gap(Widget w) => Padding(padding: const EdgeInsetsDirectional.only(end: Space.sm), child: w);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
      child: Row(children: [
        gap(_Menu<ExternalType>(label: l.type, value: f.type, items: [for (final t in ExternalType.values) (t, externalTypeLabel(l, t))], onPick: (v) => onChanged(next(type: () => v)))),
        gap(_Menu<ExternalField>(label: l.field, value: f.field, items: [for (final t in ExternalField.values) (t, fieldLabel(l, t))], onPick: (v) => onChanged(next(field: () => v)))),
        gap(FilterChip(label: Text(l.free), selected: f.free ?? false, onSelected: (v) => onChanged(next(free: () => v ? true : null)))),
        gap(FilterChip(label: Text(l.online), selected: f.online ?? false, onSelected: (v) => onChanged(next(online: () => v ? true : null)))),
        gap(FilterChip(label: Text(l.inPerson), selected: f.online == false, onSelected: (v) => onChanged(next(online: () => v ? false : null)))),
      ]),
    );
  }
}

class _Menu<T> extends StatelessWidget {
  const _Menu({required this.label, required this.value, required this.items, required this.onPick});
  final String label;
  final T? value;
  final List<(T, String)> items;
  final ValueChanged<T?> onPick;
  @override
  Widget build(BuildContext context) => MenuAnchor(
        menuChildren: [
          MenuItemButton(onPressed: () => onPick(null), child: Text(context.l.all)),
          for (final i in items) MenuItemButton(onPressed: () => onPick(i.$1), child: Text(i.$2)),
        ],
        builder: (_, c, _) => FilterChip(
          label: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(value == null ? label : items.firstWhere((i) => i.$1 == value).$2),
            Icon(Icons.arrow_drop_down_rounded, size: 18, color: value == null ? context.colors.muted : context.colors.onPrimary),
          ]),
          selected: value != null, showCheckmark: false, onSelected: (_) => c.isOpen ? c.close() : c.open(),
        ),
      );
}
