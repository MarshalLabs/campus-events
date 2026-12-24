import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/auth.dart' show Faculty, normalizeDigits;
import '../../auth/presentation/providers.dart';
import '../../campus_map/domain/place.dart';
import '../../campus_map/presentation/position.dart';
import '../../campus_map/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_labels.dart';
import '../../events/presentation/providers.dart';
import '../domain/organizer.dart';
import 'providers.dart';

class EventFormScreen extends ConsumerWidget {
  const EventFormScreen({super.key, this.clubId, this.eventId});
  final String? clubId, eventId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    void retry() {
      ref.invalidate(placesProvider);
      if (eventId != null) ref.invalidate(eventProvider(eventId!));
    }

    if (eventId != null) ref.watch(eventProvider(eventId!)); // Load both at once.
    return Scaffold(
      appBar: AppBar(title: Text(eventId == null ? l.createEvent : l.editEvent)),
      body: AsyncView<List<Place>>(
        value: ref.watch(placesProvider), onRetry: retry,
        builder: (places) => eventId == null
            ? EventForm(clubId: clubId!, places: places)
            : AsyncView<Event>(value: ref.watch(eventProvider(eventId!)), onRetry: retry, builder: (e) => EventForm(clubId: e.club.id, places: places, start: e)),
      ),
    );
  }
}

class EventForm extends ConsumerStatefulWidget {
  const EventForm({super.key, required this.clubId, required this.places, this.start});
  final String clubId;
  final List<Place> places;
  final Event? start;
  @override
  ConsumerState<EventForm> createState() => _EventFormState();
}

class _EventFormState extends ConsumerState<EventForm> {
  final _key = GlobalKey<FormState>();
  late final e = widget.start;
  late final _c = {
    'titleAr': e?.titleAr, 'titleEn': e?.titleEn, 'descAr': e?.descriptionAr, 'descEn': e?.descriptionEn, 'booth': e?.booth?.name,
    'capacity': e?.capacity?.toString(), 'url': e?.registrationUrl, 'radius': e?.checkInRadius?.toString(),
  }.map((k, v) => MapEntry(k, TextEditingController(text: v)));
  late EventType? _type = e?.type;
  late DateTime? _starts = e?.startsAt, _ends = e?.endsAt;
  late String? _place = e?.place?.id, _faculty = e?.faculty?.id;
  late LatLng? _pin = e?.booth == null ? null : LatLng(e!.booth!.lat, e!.booth!.lng);
  late bool _hasBooth = e?.booth != null, _form = e?.usesGoogleForm ?? false, _walkIns = e?.allowsWalkIns ?? false, _distance = e?.checkInRadius != null;
  bool _tried = false;

  /// Set after the first save, so a second try updates the same draft.
  late String? _id = e?.id;

  /// After approval only time, place, description and seats can change.
  bool get _published => e?.status == EventStatus.published;
  bool get _pending => e?.status == EventStatus.pending;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _v(String k) => _c[k]!.text.trim();
  int? _int(String k) => int.tryParse(normalizeDigits(_v(k)));

  Future<void> _pickPin() async {
    final p = await Navigator.push<LatLng>(context, MaterialPageRoute(fullscreenDialog: true, builder: (_) => PinPicker(start: _pin)));
    if (p != null) setState(() => _pin = p);
  }

  Future<void> _save({required bool submit}) async {
    final l = context.l;
    setState(() => _tried = true);
    final ok = _key.currentState!.validate();
    if (!ok || _starts == null || _ends == null || !_ends!.isAfter(_starts!) || (_hasBooth && _pin == null)) return context.say(l.checkForm);
    final repo = ref.read(organizerRepositoryProvider);
    final id = await repo.saveEvent(
        EventDraft(clubId: widget.clubId, titleAr: _v('titleAr'), titleEn: _v('titleEn'), descriptionAr: _v('descAr'), descriptionEn: _v('descEn'), type: _type!, startsAt: _starts!, endsAt: _ends!,
            facultyId: _faculty, placeId: _place, boothName: _hasBooth ? _v('booth') : null, boothLat: _hasBooth ? _pin!.latitude : null, boothLng: _hasBooth ? _pin!.longitude : null,
            capacity: _form ? null : _int('capacity'), registrationUrl: _form ? _v('url') : null, allowsWalkIns: _walkIns, checkInRadius: _distance ? _int('radius') : null),
        id: _id);
    _id = id;
    if (submit) await repo.submit(id);
    ref.invalidate(clubEventsProvider(widget.clubId));
    ref.invalidate(eventProvider(id));
    ref.invalidate(upcomingEventsProvider);
    if (!mounted) return;
    context.say(submit ? l.sentForApproval : (_published ? l.changesLive : _pending ? l.changesSavedPending : l.draftSaved));
    e == null ? context.pushReplacement('/organizer/event/$id') : context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, lang = context.lang;
    final faculties = ref.watch(facultiesProvider).value ?? const <Faculty>[];
    // A club without a faculty has no default, and the server needs one.
    final clubs = ref.watch(clubsProvider).value ?? const <Club>[];
    final needsFaculty = clubs.any((c) => c.id == widget.clubId && c.facultyId == null);
    String? number(String v) => (int.tryParse(normalizeDigits(v)) ?? 0) < 1 ? l.numberNeeded : null;
    return Column(children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xxl),
          child: Form(
            key: _key,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (_published) Notice(l.publishedEditNote, tone: Tone.warning),
              if (e?.rejectionReason != null && e!.status == EventStatus.rejected) Notice(l.rejectedBecause(e!.rejectionReason!), tone: Tone.danger),
              FormText(controller: _c['titleAr']!, label: l.titleAr, max: 140, enabled: !_published),
              FormText(controller: _c['titleEn']!, label: l.titleEn, max: 140, enabled: !_published),
              FormChoice<EventType>(label: l.type, value: _type, items: [for (final t in EventType.values) (t, eventTypeLabel(l, t))], onChanged: _published ? null : (v) => _type = v),
              FormMoment(label: l.starts, value: _starts, error: _tried && _starts == null ? l.requiredField : null, onChanged: (v) => setState(() => _starts = v)),
              FormMoment(label: l.ends, value: _ends, onChanged: (v) => setState(() => _ends = v),
                  error: !_tried ? null : (_ends == null ? l.requiredField : (_starts != null && !_ends!.isAfter(_starts!) ? l.endAfterStart : null))),
              FormChoice<String>(label: l.place, value: _place, required: !_hasBooth, items: [for (final p in widget.places) (p.id, [p.name(lang), p.parent?.name(lang)].nonNulls.join(context.comma))], onChanged: (v) => setState(() => _place = v)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.hasBooth), subtitle: Text(l.hasBoothHelp), value: _hasBooth, onChanged: (v) => setState(() => _hasBooth = v)),
              if (_hasBooth) ...[
                FormText(controller: _c['booth']!, label: l.boothName, max: 80),
                const SizedBox(height: Space.md),
                OutlinedButton.icon(onPressed: _pickPin, icon: Icon(_pin == null ? Icons.add_location_alt_outlined : Icons.check_rounded), label: Text(_pin == null ? l.dropPin : l.movePin)),
                if (_tried && _pin == null) Text(l.pinNeeded, style: context.text.bodySmall!.copyWith(color: context.colors.danger)),
              ],
              FormText(controller: _c['descAr']!, label: l.descriptionAr, required: false, lines: 3, max: 4000),
              FormText(controller: _c['descEn']!, label: l.descriptionEn, required: false, lines: 3, max: 4000),
              SectionTitle(l.registration),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.useGoogleForm), subtitle: Text(l.useGoogleFormHelp), value: _form, onChanged: _published ? null : (v) => setState(() => _form = v)),
              if (_form)
                FormText(controller: _c['url']!, label: l.formLink, type: TextInputType.url, ltrText: true, enabled: !_published, validator: (v) => httpsError(context, v))
              else
                FormText(controller: _c['capacity']!, label: l.seats, help: l.seatsHelp, required: false, type: TextInputType.number, validator: number),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.walkIns), subtitle: Text(l.walkInsHelp), value: _walkIns, onChanged: _published ? null : (v) => setState(() => _walkIns = v)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.checkDistance), subtitle: Text(l.checkDistanceHelp), value: _distance, onChanged: _published ? null : (v) => setState(() {
                _distance = v;
                if (v && _v('radius').isEmpty) _c['radius']!.text = '150';
              })),
              if (_distance) FormText(controller: _c['radius']!, label: l.distanceMeters, type: TextInputType.number, enabled: !_published, validator: (v) => (_int('radius') ?? 0) < 30 || _int('radius')! > 2000 ? l.distanceRange : null),
              FormChoice<String>(label: l.facultyOnForm, required: needsFaculty, value: _faculty, items: [for (final f in faculties) (f.id, f.name(lang))], onChanged: _published ? null : (v) => _faculty = v),
              const SizedBox(height: Space.lg),
              Notice(l.pointsByAdmin),
            ]),
          ),
        ),
      ),
      BottomAction(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (_published || _pending)
            BusyButton(label: l.saveChanges, onPressed: () => _save(submit: false))
          else ...[
            BusyButton(label: l.submitForApproval, onPressed: () => _save(submit: true)),
            const SizedBox(height: Space.sm),
            BusyButton(label: l.saveDraft, outlined: true, onPressed: () => _save(submit: false)),
          ],
        ]),
      ),
    ]);
  }
}

/// Tap the map where the booth will stand.
class PinPicker extends ConsumerStatefulWidget {
  const PinPicker({super.key, this.start});
  final LatLng? start;
  @override
  ConsumerState<PinPicker> createState() => _PinPickerState();
}

class _PinPickerState extends ConsumerState<PinPicker> {
  late LatLng _at = widget.start ?? const LatLng(32.0389, 35.9014);
  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(l.dropPin)),
      body: FlutterMap(
        options: MapOptions(initialCenter: _at, initialZoom: 17.5, minZoom: 14, maxZoom: 19, interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate), backgroundColor: c.soft, onTap: (_, p) => setState(() => _at = p)),
        children: [
          ref.watch(mapTilesProvider)(),
          MarkerLayer(markers: [Marker(point: _at, width: 48, height: 48, alignment: Alignment.topCenter, child: Icon(Icons.location_on_rounded, size: 48, color: c.danger, semanticLabel: l.boothPin))]),
          const MapCredit(),
        ],
      ),
      bottomNavigationBar: BottomAction(note: l.dropPinHelp, child: FilledButton(onPressed: () => Navigator.pop(context, _at), child: Text(l.usePin))),
    );
  }
}
