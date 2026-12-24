import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../domain/external_event.dart';
import 'external_labels.dart';
import 'providers.dart';

/// Admins publish directly; a club's suggestion waits for approval.
class ExternalFormScreen extends ConsumerWidget {
  const ExternalFormScreen({super.key, this.clubId, this.id});
  final String? clubId, id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final title = id != null ? l.editListing : (clubId != null ? l.suggestOutside : l.addOutside);
    if (id == null) return _Form(title: title, clubId: clubId);
    final e = ref.watch(externalEventProvider(id!));
    return e.value != null
        ? _Form(title: title, clubId: e.value!.clubId, start: e.value)
        : PlainPage(title: title, body: AsyncView<ExternalEvent>(value: e, onRetry: () => ref.invalidate(externalEventProvider(id!)), builder: (_) => const LoadingState()));
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.title, this.clubId, this.start});
  final String title;
  final String? clubId;
  final ExternalEvent? start;
  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _key = GlobalKey<FormState>();
  late final e = widget.start;
  late final _c = {
    'titleAr': e?.titleAr, 'titleEn': e?.titleEn, 'descAr': e?.descriptionAr, 'descEn': e?.descriptionEn, 'organizer': e?.organizer, 'url': e?.officialUrl,
    'city': e?.city, 'place': e?.place, 'fee': e == null || e!.fee == 0 ? null : '${e!.fee}', 'who': e?.eligibility, 'team': e?.teamSize,
  }.map((k, v) => MapEntry(k, TextEditingController(text: v)));
  late ExternalType? _type = e?.type;
  late ExternalField? _field = e?.field;
  late DateTime? _starts = e?.startsAt, _ends = e?.endsAt, _deadline = e?.deadline;
  late bool _online = e?.isOnline ?? false;
  bool _tried = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? _error(DateTime? v, [bool ok = true, String? message]) => !_tried ? null : (v == null ? context.l.requiredField : (ok ? null : message));
  String _v(String k) => _c[k]!.text.trim();
  String? _n(String k) => _v(k).isEmpty ? null : _v(k);

  Future<void> _save() async {
    setState(() => _tried = true);
    final ok = _key.currentState!.validate();
    if (!ok || _starts == null || _ends == null || _deadline == null || !_ends!.isAfter(_starts!) || _deadline!.isAfter(_ends!)) return context.say(context.l.checkForm);
    await ref.read(externalRepositoryProvider).save(
        ExternalDraft(titleAr: _v('titleAr'), titleEn: _v('titleEn'), descriptionAr: _v('descAr'), descriptionEn: _v('descEn'), type: _type!, field: _field!, organizer: _v('organizer'),
            startsAt: _starts!, endsAt: _ends!, deadline: _deadline!, isOnline: _online, officialUrl: _v('url'), city: _online ? null : _n('city'), place: _online ? null : _n('place'),
            fee: double.tryParse(_v('fee')) ?? 0, eligibility: _n('who'), teamSize: _n('team'), clubId: widget.clubId),
        id: e?.id);
    ref.invalidate(externalSearchProvider);
    ref.invalidate(waitingExternalProvider);
    if (e != null) ref.invalidate(externalEventProvider(e!.id));
    if (!mounted) return;
    context.say(widget.clubId != null ? context.l.suggestionSent : context.l.saved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return PlainPage(
      title: widget.title,
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.xxl),
          child: Form(
            key: _key,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (widget.clubId != null) Notice(l.suggestNote),
              FormText(controller: _c['titleAr']!, label: l.titleAr, dir: TextDirection.rtl, max: 140),
              FormText(controller: _c['titleEn']!, label: l.titleEn, dir: TextDirection.ltr, max: 140),
              FormChoice(label: l.type, value: _type, items: [for (final t in ExternalType.values) (t, externalTypeLabel(l, t))], onChanged: (v) => _type = v),
              FormChoice(label: l.field, value: _field, items: [for (final t in ExternalField.values) (t, fieldLabel(l, t))], onChanged: (v) => _field = v),
              FormText(controller: _c['organizer']!, label: l.organizer, max: 140),
              FormText(controller: _c['url']!, label: l.officialSite, help: l.officialSiteHelp(ltr('https://')), type: TextInputType.url, ltrText: true, validator: (v) => httpsError(context, v)),
              FormMoment(label: l.starts, value: _starts, error: _error(_starts), onChanged: (v) => setState(() => _starts = v)),
              FormMoment(label: l.ends, value: _ends, error: _error(_ends, _starts == null || (_ends?.isAfter(_starts!) ?? true), l.endAfterStart), onChanged: (v) => setState(() => _ends = v)),
              FormMoment(label: l.deadline, value: _deadline, error: _error(_deadline, _ends == null || !(_deadline?.isAfter(_ends!) ?? false), l.deadlineBeforeEnd), onChanged: (v) => setState(() => _deadline = v)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.isOnline), value: _online, onChanged: (v) => setState(() => _online = v)),
              if (!_online) ...[FormText(controller: _c['city']!, label: l.city, max: 80), FormText(controller: _c['place']!, label: l.place, required: false, max: 140)],
              FormText(controller: _c['fee']!, label: l.fee, required: false, help: l.feeHelp, type: const TextInputType.numberWithOptions(decimal: true), validator: (v) => (double.tryParse(v) ?? -1) < 0 ? l.numberNeeded : null),
              FormText(controller: _c['who']!, label: l.whoCanJoin, required: false, max: 300),
              FormText(controller: _c['team']!, label: l.teamSize, required: false, max: 80),
              FormText(controller: _c['descAr']!, label: l.descriptionAr, dir: TextDirection.rtl, required: false, lines: 3, max: 4000),
              FormText(controller: _c['descEn']!, label: l.descriptionEn, dir: TextDirection.ltr, required: false, lines: 3, max: 4000),
            ]),
          ),
        ),
      bottomNavigationBar: BottomAction(child: BusyButton(label: widget.clubId != null ? l.sendSuggestion : l.publish, onPressed: _save)),
    );
  }
}
