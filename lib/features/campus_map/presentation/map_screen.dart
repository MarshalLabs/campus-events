import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_screen.dart' show HallSteps;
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
      builder: (_) => ConstrainedBox(constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75), child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xl), child: child)));

  Marker _pin({required LatLng at, required String label, required IconData icon, required VoidCallback onTap, bool strong = false}) => Marker(
        point: at, width: 150, height: 74, alignment: Alignment.topCenter,
        child: Semantics(
          button: true, label: label,
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque, onTap: onTap,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Container(
                    constraints: const BoxConstraints(maxWidth: 150), padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 2),
                    decoration: BoxDecoration(color: context.colors.surface, borderRadius: Corner.small, border: Border.all(color: context.colors.line)),
                    child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelSmall),
                  ),
                  Container(
                    width: 36, height: 36, margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(color: strong ? context.colors.accent : context.colors.primary, shape: BoxShape.circle, border: Border.all(color: context.colors.surface, width: 2)),
                    child: Icon(icon, size: 20, color: strong ? context.colors.onAccent : context.colors.onPrimary),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );

  Widget _placeSheet(Place p, List<Place> all) {
    final halls = all.where((x) => x.parent?.id == p.id).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(p.name(context.lang), style: context.text.titleLarge),
      const SizedBox(height: Space.md),
      BusyButton(label: context.l.getDirections, icon: Icons.directions_walk_rounded, onPressed: () => openDirections(context, ref, (lat: p.lat, lng: p.lng))),
      if (!p.isVerified) Padding(padding: const EdgeInsets.only(top: Space.md), child: Notice(context.l.placeUnverified, tone: Tone.warning, icon: Icons.report_gmailerrorred_rounded)),
      if (halls.isNotEmpty) SectionTitle(context.l.halls),
      for (final h in halls) ExpansionTile(title: Text(h.name(context.lang)), tilePadding: EdgeInsets.zero, children: [HallSteps(place: h)]),
    ]);
  }

  Widget _eventSheet(Event e, {required bool link}) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(e.title(context.lang), style: context.text.titleLarge),
        const SizedBox(height: Space.xs),
        Text(e.placeName(context.lang), style: context.text.bodyLarge),
        Text('${context.dates.date(e.startsAt)}${context.comma}${context.dates.time(e.startsAt)}', style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
        if (e.booth?.description?.isNotEmpty ?? false) Text(e.booth!.description!),
        const SizedBox(height: Space.md),
        BusyButton(label: context.l.getDirections, icon: Icons.directions_walk_rounded, onPressed: () => openDirections(context, ref, e.point)),
        if (link)
          TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.push('/event/${e.id}');
              },
              child: Text(context.l.eventDetails)),
        if (e.place != null) HallSteps(place: e.place!),
      ]);

  @override
  Widget build(BuildContext context) {
    final l = context.l, now = ref.watch(clockProvider);
    final target = widget.eventId == null ? null : ref.watch(eventProvider(widget.eventId!)).value;
    final booths = (ref.watch(upcomingEventsProvider).value ?? const <Event>[]).where((e) => e.booth != null && !e.hasEnded(now) && e.id != target?.id);
    void retry() {
      ref.invalidate(placesProvider);
      if (widget.eventId != null) ref.invalidate(eventProvider(widget.eventId!));
    }

    return Scaffold(
      appBar: AppBar(title: Text(target?.title(context.lang) ?? l.campusMap)),
      body: AsyncView(
        value: ref.watch(placesProvider), onRetry: retry,
        builder: (places) {
          if (widget.eventId != null && target == null) {
            return AsyncView(value: ref.watch(eventProvider(widget.eventId!)), onRetry: retry, builder: (_) => const LoadingState());
          }
          final p = target?.point;
          return FlutterMap(
            mapController: _map,
            options: MapOptions(initialCenter: p == null ? const LatLng(32.0389, 35.9014) : LatLng(p.lat, p.lng), initialZoom: 17, minZoom: 14, maxZoom: 19,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate), backgroundColor: context.colors.soft),
            children: [
              ref.watch(mapTilesProvider)(),
              MarkerLayer(markers: [
                for (final x in places.where((x) => x.type != 'hall'))
                  _pin(at: LatLng(x.lat, x.lng), label: x.name(context.lang), icon: x.type == 'outdoor' ? Icons.park_outlined : Icons.apartment_rounded, onTap: () => _sheet(_placeSheet(x, places))),
                for (final e in booths) _pin(at: LatLng(e.booth!.lat, e.booth!.lng), label: e.booth!.name, icon: Icons.storefront_outlined, strong: true, onTap: () => _sheet(_eventSheet(e, link: true))),
                if (p != null) _pin(at: LatLng(p.lat, p.lng), label: target!.placeName(context.lang), icon: Icons.flag_rounded, strong: true, onTap: () => _sheet(_eventSheet(target, link: false))),
                if (_me != null)
                  Marker(point: _me!, width: 24, height: 24, child: Semantics(label: l.yourPosition, child: Container(decoration: BoxDecoration(color: context.colors.success, shape: BoxShape.circle, border: Border.all(color: context.colors.surface, width: 4))))),
              ]),
              const MapCredit(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(heroTag: null, backgroundColor: context.colors.surface, foregroundColor: context.colors.primary, tooltip: l.showMyPosition, onPressed: _showMe, child: const Icon(Icons.my_location_rounded)),
      bottomNavigationBar: target == null ? null : BottomAction(child: BusyButton(label: l.getDirections, icon: Icons.directions_walk_rounded, onPressed: () => openDirections(context, ref, target.point))),
    );
  }
}
