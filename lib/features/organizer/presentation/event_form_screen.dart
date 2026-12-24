import 'dart:async';
import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/files.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/auth.dart' show Faculty, normalizeDigits;
import '../../auth/presentation/providers.dart';
import '../../campus_map/domain/place.dart';
import '../../campus_map/presentation/position.dart';
import '../../campus_map/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_labels.dart';
import '../../events/presentation/event_screen.dart' show EventPage;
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
    Widget waiting(Widget body) => Scaffold(body: Column(children: [PageHeader(title: eventId == null ? l.createEvent : l.editEvent), Expanded(child: body)]));
    final places = ref.watch(placesProvider);
    if (!places.hasValue) return waiting(AsyncView<List<Place>>(value: places, onRetry: retry, builder: (_) => const LoadingState()));
    if (eventId == null) return EventForm(clubId: clubId!, places: places.value!);
    final e = ref.watch(eventProvider(eventId!));
    return e.hasValue ? EventForm(clubId: e.value!.club.id, places: places.value!, start: e.value) : waiting(AsyncView<Event>(value: e, onRetry: retry, builder: (_) => const LoadingState()));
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

/// Three short steps, then a preview. What is typed for a new event is kept on
/// the phone, so a call or a closed app never loses it.
class _EventFormState extends ConsumerState<EventForm> {
  static const _lastStep = 2, _preview = 3;
  final _keys = List.generate(3, (_) => GlobalKey<FormState>());
  final _scroll = ScrollController();
  late final e = widget.start;
  late final Map<String, dynamic> _kept = e == null ? _readKept() : const {};
  late final _c = {
    'titleAr': e?.titleAr, 'titleEn': e?.titleEn, 'descAr': e?.descriptionAr, 'descEn': e?.descriptionEn, 'booth': e?.booth?.name,
    'capacity': e?.capacity?.toString(), 'url': e?.registrationUrl, 'radius': e?.checkInRadius?.toString(),
  }.map((k, v) => MapEntry(k, TextEditingController(text: v ?? _kept[k] as String?)..addListener(_keep)));
  late EventType? _type = e?.type ?? EventType.values.asNameMap()[_kept['type']];
  late DateTime? _starts = e?.startsAt ?? DateTime.tryParse(_kept['starts'] ?? ''), _ends = e?.endsAt ?? DateTime.tryParse(_kept['ends'] ?? '');
  late String? _place = e?.place?.id ?? _kept['place'], _faculty = e?.faculty?.id ?? _kept['faculty'], _cover = e?.coverUrl ?? _kept['cover'];
  late LatLng? _pin = e?.booth != null ? LatLng(e!.booth!.lat, e!.booth!.lng) : _kept['lat'] == null ? null : LatLng(_kept['lat'], _kept['lng']);
  late bool _hasBooth = e == null ? _kept['hasBooth'] ?? false : e!.booth != null, _form = e == null ? _kept['form'] ?? false : e!.usesGoogleForm;
  late bool _walkIns = e == null ? _kept['walkIns'] ?? false : e!.allowsWalkIns, _distance = e == null ? _kept['distance'] ?? false : e!.checkInRadius != null;
  late bool _restored = _kept.isNotEmpty;
  bool _tried = false, _sent = false, _needsFaculty = false;
  int _step = 0;
  Timer? _timer;

  /// Set after the first save, so a second try updates the same draft.
  late String? _id = e?.id ?? _kept['id'];

  /// After approval only time, place, description, cover and seats can change.
  bool get _published => e?.status == EventStatus.published;
  bool get _pending => e?.status == EventStatus.pending;

  late final _prefs = ref.read(prefsProvider);
  late final _key = 'event-draft:${ref.read(profileProvider).value?.id}:${widget.clubId}';

  Map<String, dynamic> _readKept() {
    try {
      return jsonDecode(_prefs.getString(_key) ?? '{}') as Map<String, dynamic>;
    } catch (_) {
      return const {};
    }
  }

  void _keep() {
    if (e != null || _sent) return;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), _write);
  }

  void _write() {
    final v = {
      'id': ?_id,
      for (final c in _c.entries) if (c.value.text.isNotEmpty) c.key: c.value.text,
      'type': ?_type?.name, 'starts': ?_starts?.toIso8601String(), 'ends': ?_ends?.toIso8601String(), 'place': ?_place, 'faculty': ?_faculty, 'cover': ?_cover,
      if (_pin != null) ...{'lat': _pin!.latitude, 'lng': _pin!.longitude}, if (_hasBooth) 'hasBooth': true, if (_form) 'form': true, if (_walkIns) 'walkIns': true, if (_distance) 'distance': true,
    };
    (v.isEmpty ? _prefs.remove(_key) : _prefs.setString(_key, jsonEncode(v))).ignore();
  }

  void _set(VoidCallback change) {
    setState(change);
    _keep();
  }

  Future<void> _startOver() async {
    _timer?.cancel();
    await _prefs.remove(_key);
    for (final c in _c.values) {
      c.clear();
    }
    _timer?.cancel();
    setState(() {
      _type = null;
      _starts = _ends = _place = _faculty = _cover = _pin = null;
      _hasBooth = _form = _walkIns = _distance = _restored = _tried = false;
      _step = 0;
      _id = null;
    });
  }

  @override
  void dispose() {
    if (_timer?.isActive ?? false) {
      _timer!.cancel();
      _write();
    }
    for (final c in _c.values) {
      c.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  String _v(String k) => _c[k]!.text.trim();
  int? _int(String k) => int.tryParse(normalizeDigits(_v(k)));

  Future<void> _pickPin() async {
    final p = await Navigator.push<LatLng>(context, MaterialPageRoute(fullscreenDialog: true, builder: (_) => PinPicker(start: _pin)));
    if (p != null) _set(() => _pin = p);
  }

  Future<void> _pickCover() async {
    final f = await ref.read(filePickerProvider)();
    if (f == null || !mounted) return;
    if (!f.isImage) return context.say(context.l.imageTypes);
    if (f.size > 5 * 1024 * 1024) return context.say(context.l.coverTooBig);
    final url = await ref.read(organizerRepositoryProvider).uploadImage(widget.clubId, await f.read(), f.mime!, name: 'cover');
    if (mounted) _set(() => _cover = url);
  }

  /// True when the step on screen has no mistakes.
  bool _check() {
    if (_step > _lastStep) return true;
    setState(() => _tried = true);
    final ok = _keys[_step].currentState!.validate(), times = _starts != null && _ends != null && _ends!.isAfter(_starts!) && !(_hasBooth && _pin == null);
    if (ok && (_step != 1 || times)) return true;
    context.say(context.l.checkForm);
    return false;
  }

  /// The first step with a mistake. It reads the data, because only the step on
  /// screen has a form: a wrong number left on another step must never be saved
  /// as "no limit".
  int? _firstBad() {
    final radius = _int('radius'), url = _v('url');
    if (!_published && (_v('titleAr').isEmpty || _v('titleEn').isEmpty || _type == null)) return 0;
    if (_starts == null || _ends == null || !_ends!.isAfter(_starts!)) return 1;
    if (_hasBooth ? _pin == null || _v('booth').isEmpty : !widget.places.any((p) => p.id == _place)) return 1;
    if (!_form && _v('capacity').isNotEmpty && (_int('capacity') ?? 0) < 1) return 2;
    if (_published) return null; // The rest is locked.
    if (_form && (url.isEmpty || httpsError(context, url) != null)) return 2;
    if (_distance && (radius == null || radius < 30 || radius > 2000)) return 2;
    return _needsFaculty && _faculty == null ? 2 : null;
  }

  /// True when every step is right. If not, opens the first one that is not.
  bool _ready() {
    if (!_check()) return false;
    final bad = _firstBad();
    if (bad == null) return true;
    _show(bad, tried: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _keys[bad].currentState?.validate());
    context.say(context.l.checkForm);
    return false;
  }

  void _open(int step) {
    if (step > _step && !(step == _preview ? _ready() : _check())) return;
    _show(step);
  }

  void _show(int step, {bool tried = false}) {
    FocusScope.of(context).unfocus();
    setState(() {
      _step = step;
      _tried = tried;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _save({required bool submit}) async {
    final l = context.l;
    if (!_ready()) return;
    // The leader may leave before the server answers, so nothing below needs this screen.
    final repo = ref.read(organizerRepositoryProvider), box = ProviderScope.containerOf(context, listen: false), prefs = _prefs, key = _key, clubId = widget.clubId;
    void refresh(String id) {
      box.invalidate(clubEventsProvider(clubId));
      box.invalidate(eventProvider(id));
      box.invalidate(upcomingEventsProvider);
    }

    final id = await repo.saveEvent(
        EventDraft(clubId: widget.clubId, titleAr: _v('titleAr'), titleEn: _v('titleEn'), descriptionAr: _v('descAr'), descriptionEn: _v('descEn'), type: _type!, startsAt: _starts!, endsAt: _ends!,
            facultyId: _faculty, placeId: _place, boothName: _hasBooth ? _v('booth') : null, boothLat: _hasBooth ? _pin!.latitude : null, boothLng: _hasBooth ? _pin!.longitude : null, coverUrl: _cover,
            capacity: _form ? null : _int('capacity'), registrationUrl: _form ? _v('url') : null, allowsWalkIns: _walkIns, checkInRadius: _distance ? _int('radius') : null),
        id: _id);
    _id = id;
    _timer?.cancel();
    refresh(id);
    if (submit) {
      // If sending fails, the copy on the phone knows its draft, so nothing is lost or made twice.
      if (e == null) _write();
      await repo.submit(id);
      refresh(id);
    }
    _sent = true;
    _timer?.cancel();
    if (e == null || _readKept()['id'] == id) await prefs.remove(key); // The server has it now.
    if (!mounted) return;
    context.say(submit ? l.sentForApproval : (_published ? l.changesLive : _pending ? l.changesSavedPending : l.draftSaved));
    e == null ? context.pushReplacement('/organizer/event/$id') : context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, names = [l.stepWhat, l.stepWhen, l.stepRegistration];
    final onlySave = _published || _pending, preview = _step == _preview, club = _club;
    // A club without a faculty has no default, and the server needs one.
    _needsFaculty = club != null && club.facultyId == null;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (done, _) => done ? null : _open(_step - 1),
      child: Scaffold(
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PageHeader(title: preview ? l.stepPreview : names[_step], sub: preview ? l.previewNote : (e == null ? l.createEvent : l.editEvent)),
          if (!preview)
            onlySave || e != null
                ? Padding(padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.sm), child: Wrap(spacing: Space.sm, children: [for (final (i, n) in names.indexed) ChoiceChip(label: Text(n), selected: i == _step, onSelected: (_) => _open(i))]))
                : Semantics(
                    label: l.stepReached(_step + 1, 3, names[_step]), liveRegion: true, container: true,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.sm),
                      child: Row(children: [for (var i = 0; i < 3; i++) Expanded(child: Container(height: 6, margin: EdgeInsetsDirectional.only(end: i == 2 ? 0 : 6), decoration: BoxDecoration(color: i <= _step ? context.colors.primary : context.colors.line, borderRadius: BorderRadius.circular(3))))]),
                    ),
                  ),
          Expanded(
            child: preview
                ? EventPage(event: _asEvent(), preview: true)
                : SingleChildScrollView(
                    controller: _scroll, padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.xxl),
                    child: Form(key: _keys[_step], child: Column(key: ValueKey(_step), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (_restored) Row(children: [Expanded(child: Text(l.draftRestored, style: context.text.bodyMedium!.copyWith(color: context.colors.muted))), TextButton(onPressed: _startOver, child: Text(l.startOver))]),
                      if (_published) Notice(l.publishedEditNote, tone: Tone.warning),
                      if (e?.rejectionReason != null && e!.status == EventStatus.rejected) Notice(l.rejectedBecause(e!.rejectionReason!), tone: Tone.danger),
                      ...switch (_step) { 0 => _what(), 1 => _when(), _ => _registration() },
                    ])),
                  ),
          ),
        ]),
        bottomNavigationBar: BottomAction(
          note: e == null && _step == 0 ? l.savedOnPhone : null,
          child: onlySave
              ? BusyButton(label: l.saveChanges, onPressed: () => _save(submit: false))
              : !preview
                  ? FilledButton(key: const Key('continue'), onPressed: () => _open(_step + 1), child: Text(_step == _lastStep ? l.stepPreview : l.continueStep))
                  : Column(mainAxisSize: MainAxisSize.min, children: [
                      BusyButton(label: l.submitForApproval, onPressed: () => _save(submit: true)),
                      const SizedBox(height: Space.sm),
                      BusyButton(label: l.saveDraft, outlined: true, onPressed: () => _save(submit: false)),
                    ]),
        ),
      ),
    );
  }

  List<Widget> _what() {
    final l = context.l;
    return [
      FormText(controller: _c['titleAr']!, label: l.titleAr, dir: TextDirection.rtl, max: 140, enabled: !_published),
      FormText(controller: _c['titleEn']!, label: l.titleEn, dir: TextDirection.ltr, max: 140, enabled: !_published),
      FormChoice<EventType>(label: l.type, value: _type, items: [for (final t in EventType.values) (t, eventTypeLabel(l, t))], onChanged: _published ? null : (v) => _set(() => _type = v)),
      FormText(controller: _c['descAr']!, label: l.descriptionAr, dir: TextDirection.rtl, required: false, lines: 3, max: 4000),
      FormText(controller: _c['descEn']!, label: l.descriptionEn, dir: TextDirection.ltr, required: false, lines: 3, max: 4000),
      SectionTitle(l.coverPhoto),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        EventArt(_type ?? EventType.other, cover: _cover, width: 84, height: 104),
        const SizedBox(width: Space.lg),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.coverHelp, style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
          const SizedBox(height: Space.sm),
          BusyButton(label: l.chooseCover, outlined: true, expand: false, onPressed: _pickCover),
          if (_cover != null) TextButton(onPressed: () => _set(() => _cover = null), child: Text(l.removeCover)),
        ])),
      ]),
    ];
  }

  List<Widget> _when() {
    final l = context.l, lang = context.lang;
    return [
      FormMoment(label: l.starts, value: _starts, error: _tried && _starts == null ? l.requiredField : null, onChanged: (v) => _set(() => _starts = v)),
      FormMoment(label: l.ends, value: _ends, near: _starts, onChanged: (v) => _set(() => _ends = v),
          error: !_tried ? null : (_ends == null ? l.requiredField : (_starts != null && !_ends!.isAfter(_starts!) ? l.endAfterStart : null))),
      FormChoice<String>(label: l.place, value: _place, required: !_hasBooth, items: [for (final p in widget.places) (p.id, [p.name(lang), p.parent?.name(lang)].nonNulls.join(context.comma))], onChanged: (v) => _set(() => _place = v)),
      const SizedBox(height: Space.sm),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.hasBooth), subtitle: Text(l.hasBoothHelp), value: _hasBooth, onChanged: (v) => _set(() => _hasBooth = v)),
      if (_hasBooth) ...[
        FormText(controller: _c['booth']!, label: l.boothName, max: 80),
        const SizedBox(height: Space.md),
        OutlinedButton.icon(onPressed: _pickPin, icon: Icon(_pin == null ? Icons.add_location_alt_outlined : Icons.check_rounded), label: Text(_pin == null ? l.dropPin : l.movePin)),
        if (_tried && _pin == null) Text(l.pinNeeded, style: context.text.bodySmall!.copyWith(color: context.colors.danger)),
      ],
    ];
  }

  List<Widget> _registration() {
    final l = context.l, faculties = ref.watch(facultiesProvider).value ?? const <Faculty>[];
    String? number(String v) => (int.tryParse(normalizeDigits(v)) ?? 0) < 1 ? l.numberNeeded : null;
    return [
      SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.useGoogleForm), subtitle: Text(l.useGoogleFormHelp), value: _form, onChanged: _published ? null : (v) => _set(() => _form = v)),
      if (_form)
        FormText(controller: _c['url']!, label: l.formLink, type: TextInputType.url, ltrText: true, enabled: !_published, validator: (v) => httpsError(context, v))
      else
        FormText(controller: _c['capacity']!, label: l.seats, help: l.seatsHelp, required: false, type: TextInputType.number, validator: number),
      const SizedBox(height: Space.sm),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.walkIns), subtitle: Text(l.walkInsHelp), value: _walkIns, onChanged: _published ? null : (v) => _set(() => _walkIns = v)),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.checkDistance), subtitle: Text(l.checkDistanceHelp), value: _distance, onChanged: _published ? null : (v) => _set(() {
        _distance = v;
        if (v && _v('radius').isEmpty) _c['radius']!.text = '150';
      })),
      if (_distance) FormText(controller: _c['radius']!, label: l.distanceMeters, type: TextInputType.number, enabled: !_published, validator: (v) => (_int('radius') ?? 0) < 30 || _int('radius')! > 2000 ? l.distanceRange : null),
      FormChoice<String>(label: l.facultyOnForm, required: _needsFaculty, value: _faculty, items: [for (final f in faculties) (f.id, f.name(context.lang))], onChanged: _published ? null : (v) => _set(() => _faculty = v)),
      const SizedBox(height: Space.lg),
      Notice(l.pointsByAdmin),
    ];
  }

  Club? get _club => (ref.watch(clubsProvider).value ?? const <Club>[]).where((c) => c.id == widget.clubId).firstOrNull;

  /// The draft as students would see it. Nothing here is sent.
  Event _asEvent() {
    final club = e?.club ?? _club ?? Club(id: widget.clubId, nameAr: '', nameEn: ''), faculties = ref.watch(facultiesProvider).value ?? const <Faculty>[];
    return Event(
      id: _id ?? '', club: club, faculty: faculties.where((f) => f.id == (_faculty ?? club.facultyId)).firstOrNull, titleAr: _v('titleAr'), titleEn: _v('titleEn'), descriptionAr: _v('descAr'), descriptionEn: _v('descEn'),
      type: _type!, status: EventStatus.draft, startsAt: _starts!, endsAt: _ends!, checkInOpensAt: _starts!, checkInClosesAt: _ends!, place: widget.places.where((p) => p.id == _place).firstOrNull,
      booth: _hasBooth ? Booth(name: _v('booth'), lat: _pin!.latitude, lng: _pin!.longitude) : null, capacity: _form ? null : _int('capacity'), registrationUrl: _form ? _v('url') : null, allowsWalkIns: _walkIns, coverUrl: _cover,
    );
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
    return PlainPage(
      title: l.dropPin,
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
