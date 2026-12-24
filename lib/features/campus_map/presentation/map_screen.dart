import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/account_button.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_card.dart';
import '../../events/presentation/providers.dart';
import '../domain/place.dart';
import 'directions.dart';
import 'position.dart';
import 'providers.dart';

/// The campus centre used by the university's own interactive map page.
const campusCentre = LatLng(32.04062, 35.90077);

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, this.eventId});

  /// When set, the map opens on this event's place.
  final String? eventId;
  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  StreamSubscription<LatLng>? _sub;
  LatLng? _me;
  bool _list = false;
  final _map = MapController();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  /// Location is asked for only here, when the person taps the button.
  Future<void> _showMe() async {
    if (_sub != null) {
      if (_me != null) _map.move(_me!, 17.5);
      return;
    }
    final stream = await ref.read(livePositionProvider)();
    if (!mounted) return;
    if (stream == null) return context.say(context.l.locationDenied);
    _sub = stream.listen((p) => setState(() => _me = p), onError: (Object _) => mounted ? context.say(context.l.locationDenied) : null);
  }

  void _sheet(Widget child) => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true,
      builder: (_) => ConstrainedBox(constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75), child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.xl), child: child)));

  void _go(String route) {
    Navigator.pop(context); // The sheet.
    context.push(route);
  }

  Widget _buttons(String route, ({double lat, double lng})? point) => ButtonPair(
        firstFlex: 3, secondFlex: 2,
        first: BusyButton(label: context.l.directions, icon: GateIcon.walk, onPressed: () async => _go(route)),
        second: OutlinedButton(onPressed: () => openDirections(context, ref, point), child: Text(context.l.googleMaps, textAlign: TextAlign.center)),
      );

  List<Event> _at(Place p, List<Event> events) => events.where((e) => e.booth == null && (e.place?.id == p.id || e.place?.parent?.id == p.id)).toList();

  Widget _placeSheet(Place p, List<Place> all, List<Event> events) {
    final l = context.l, halls = all.where((x) => x.parent?.id == p.id).toList(), here = _at(p, events);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(header: true, headingLevel: 1, container: true, child: Text(p.name(context.lang), style: context.text.headlineSmall)),
      const SizedBox(height: Space.md),
      _buttons('/place/${p.id}/directions', (lat: p.lat, lng: p.lng)),
      if (!p.isVerified) Padding(padding: const EdgeInsets.only(top: Space.md), child: Notice(l.placeUnverified, tone: Tone.warning, icon: Icons.report_gmailerrorred_rounded)),
      if (here.isNotEmpty) SectionTitle(l.tabEvents),
      for (final e in here) EventCard(e, showDate: true, onTap: () => _go('/event/${e.id}')),
      if (halls.isNotEmpty) SectionTitle(l.halls),
      for (final h in halls) LinkRow(icon: Icons.meeting_room_outlined, label: h.name(context.lang), sub: h.floor == null ? null : l.floor(h.floor!), onTap: () => _go('/place/${h.id}/directions')),
    ]);
  }

  Widget _eventSheet(Event e, {required bool link}) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        EventCard(e, showDate: true, onTap: link ? () => _go('/event/${e.id}') : () => Navigator.pop(context)),
        if (e.booth?.description?.isNotEmpty ?? false) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Text(e.booth!.description!)),
        const SizedBox(height: Space.md),
        _buttons('/event/${e.id}/directions', e.point),
      ]);

  @override
  Widget build(BuildContext context) {
    final l = context.l, now = ref.watch(clockProvider), lang = context.lang, isTab = widget.eventId == null;
    final target = isTab ? null : ref.watch(eventProvider(widget.eventId!)).value;
    final events = (ref.watch(upcomingEventsProvider).value ?? const <Event>[]).where((e) => !e.hasEnded(now) && e.id != target?.id).toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    void retry() {
      ref.invalidate(placesProvider);
      if (!isTab) ref.invalidate(eventProvider(widget.eventId!));
    }

    final toggle = CircleAction(key: const Key('map-list'), icon: _list ? GateIcon.map : Icons.format_list_bulleted_rounded, tooltip: _list ? l.mapView : l.mapList, onPressed: () => setState(() => _list = !_list));
    return Scaffold(
      body: Column(children: [
        isTab ? TabHeader(leading: const AccountButton(), title: l.campusMap, action: toggle) : PageHeader(title: target?.title(lang) ?? l.campusMap, sub: target?.placeName(lang), action: toggle),
        Expanded(
          child: AsyncView(
            value: ref.watch(placesProvider), onRetry: retry,
            builder: (places) {
              if (!isTab && target == null) return AsyncView(value: ref.watch(eventProvider(widget.eventId!)), onRetry: retry, builder: (_) => const LoadingState());
              final outside = places.where((x) => x.type != 'hall').toList(), booths = events.where((e) => e.booth != null).toList();
              return _list ? _asList(outside, booths, target, places, events) : _asMap(outside, booths, target, places, events);
            },
          ),
        ),
      ]),
      floatingActionButton: _list ? null : FloatingActionButton(heroTag: null, tooltip: l.showMyPosition, onPressed: _showMe, child: const Icon(Icons.my_location_rounded)),
      bottomNavigationBar: target == null ? null : BottomAction(child: BusyButton(label: l.directions, icon: GateIcon.walk, onPressed: () => context.push('/event/${target.id}/directions'))),
    );
  }

  /// Everything the pins offer, for screen readers and for anyone who prefers reading.
  Widget _asList(List<Place> places, List<Event> booths, Event? target, List<Place> all, List<Event> events) {
    final l = context.l;
    return ListView(padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.huge), children: [
      if (target != null) EventCard(target, showDate: true, onTap: () => _sheet(_eventSheet(target, link: false))),
      if (booths.isNotEmpty) SectionTitle(l.tabEvents),
      for (final e in booths) EventCard(e, showDate: true, onTap: () => _sheet(_eventSheet(e, link: true))),
      SectionTitle(l.places),
      for (final p in places)
        PictureRow(
          padding: const EdgeInsets.symmetric(vertical: 6), picture: PlaceArt(p.type == 'outdoor' ? PlaceKind.path : PlaceKind.building, photo: p.photoUrl), title: p.name(context.lang),
          line: _at(p, events).isEmpty ? null : l.dayEvents(_at(p, events).length), onTap: () => _sheet(_placeSheet(p, all, events)),
        ),
    ]);
  }

  Widget _asMap(List<Place> places, List<Event> booths, Event? target, List<Place> all, List<Event> events) {
    final p = target?.point, lang = context.lang;
    return FlutterMap(
      mapController: _map,
      options: MapOptions(initialCenter: p == null ? const LatLng(32.0389, 35.9014) : LatLng(p.lat, p.lng), initialZoom: 17, minZoom: 14, maxZoom: 19,
          interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate), backgroundColor: context.colors.soft),
      children: [
        ref.watch(mapTilesProvider)(),
        // The most important first: their labels win when two would overlap.
        _Pins([
          if (p != null) _Pin(at: LatLng(p.lat, p.lng), label: target!.placeName(lang), icon: Icons.flag_rounded, strong: true, onTap: () => _sheet(_eventSheet(target, link: false))),
          for (final e in booths) _Pin(at: LatLng(e.booth!.lat, e.booth!.lng), label: e.booth!.name, icon: Icons.storefront_outlined, strong: true, onTap: () => _sheet(_eventSheet(e, link: true))),
          for (final x in places) _Pin(at: LatLng(x.lat, x.lng), label: x.name(lang), icon: x.type == 'outdoor' ? Icons.park_outlined : Icons.apartment_rounded, onTap: () => _sheet(_placeSheet(x, all, events))),
        ], me: _me),
        const MapCredit(),
      ],
    );
  }
}

class _Pin {
  const _Pin({required this.at, required this.label, required this.icon, required this.onTap, this.strong = false});
  final LatLng at;
  final String label;
  final IconData icon;
  final bool strong;
  final VoidCallback onTap;
}

/// Pins with names. A name that would cover another pin or name waits until you zoom in.
class _Pins extends StatelessWidget {
  const _Pins(this.pins, {this.me});
  final List<_Pin> pins;
  final LatLng? me;
  static const width = 150.0, height = 78.0, dot = 48.0;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context), c = context.colors, style = context.text.labelMedium!;
    final at = [for (final p in pins) camera.getOffsetFromOrigin(p.at)];
    final dots = [for (final o in at) Rect.fromCenter(center: o.translate(0, -dot / 2), width: dot, height: dot)], taken = <Rect>[];
    final named = <bool>[];
    for (final (i, p) in pins.indexed) {
      final text = TextPainter(text: TextSpan(text: p.label, style: style), textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2), maxLines: 1)..layout(maxWidth: width - 16);
      final box = Rect.fromCenter(center: at[i].translate(0, -dot - 14), width: text.width + 20, height: 28);
      text.dispose();
      final free = !taken.any(box.overlaps) && ![for (final (k, d) in dots.indexed) if (k != i) d.deflate(8)].any(box.overlaps);
      if (free) taken.add(box);
      named.add(free);
    }
    return MarkerLayer(markers: [
      for (final i in [for (var i = pins.length - 1; i >= 0; i--) i])
        Marker(
          point: pins[i].at, width: named[i] ? width : dot, height: named[i] ? height : dot, alignment: Alignment.topCenter,
          child: Semantics(
            button: true, label: pins[i].label, onTap: pins[i].onTap,
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque, onTap: pins[i].onTap,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    if (named[i])
                      Flexible(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: width), padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 2),
                          decoration: BoxDecoration(color: c.surface, borderRadius: Corner.small),
                          child: Text(pins[i].label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
                        ),
                      ),
                    SizedBox.square(
                      dimension: dot,
                      child: Center(
                        child: Container(
                          width: 38, height: 38, decoration: BoxDecoration(color: pins[i].strong ? c.card : c.surface, shape: BoxShape.circle, border: Border.all(color: pins[i].strong ? c.surface : c.primary, width: 2)),
                          child: Icon(pins[i].icon, size: 20, color: pins[i].strong ? AppColors.onNight : c.primary),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      if (me != null)
        Marker(point: me!, width: 24, height: 24, child: Semantics(label: context.l.yourPosition, child: Container(decoration: BoxDecoration(color: c.success, shape: BoxShape.circle, border: Border.all(color: c.surface, width: 4))))),
    ]);
  }
}
