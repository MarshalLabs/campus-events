import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/auth.dart' show normalizeDigits;
import '../../events/domain/event.dart';
import 'providers.dart';

/// Sets points and the "Absence excused" label. Approves the event when it is waiting.
Future<bool?> showPointsSheet(BuildContext context, Event e) => showModalBottomSheet<bool>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _PointsSheet(e));

class _PointsSheet extends ConsumerStatefulWidget {
  const _PointsSheet(this.event);
  final Event event;
  @override
  ConsumerState<_PointsSheet> createState() => _PointsSheetState();
}

class _PointsSheetState extends ConsumerState<_PointsSheet> {
  final _key = GlobalKey<FormState>();
  late final _points = TextEditingController(text: widget.event.points?.toString());
  late bool _excused = widget.event.excusesAbsence;
  @override
  void dispose() {
    _points.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, waiting = widget.event.status == EventStatus.pending;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _key,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(waiting ? l.approveEvent : l.changePoints, style: context.text.titleLarge),
          FormText(key: const Key('points'), controller: _points, label: l.points, help: l.pointsHelp, type: TextInputType.number, max: 3, validator: (v) {
            final n = int.tryParse(normalizeDigits(v));
            return n == null || n < 0 || n > 100 ? l.pointsRange : null;
          }),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.absenceExcused), subtitle: Text(l.absenceExcusedHelp), value: _excused, onChanged: (v) => setState(() => _excused = v)),
          const SizedBox(height: Space.lg),
          BusyButton(
            label: waiting ? l.approveAndPublish : l.save,
            onPressed: () async {
              if (!_key.currentState!.validate()) return;
              final n = int.parse(normalizeDigits(_points.text.trim())), repo = ref.read(adminRepositoryProvider);
              waiting ? await repo.approve(widget.event.id, points: n, excusesAbsence: _excused) : await repo.setPoints(widget.event.id, points: n, excusesAbsence: _excused);
              if (context.mounted) Navigator.pop(context, true);
            },
          ),
        ]),
      ),
    );
  }
}
