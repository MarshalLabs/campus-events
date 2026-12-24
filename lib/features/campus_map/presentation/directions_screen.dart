import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/providers.dart';
import '../domain/place.dart';
import '../domain/route.dart';
import 'directions.dart';
import 'position.dart';
import 'providers.dart';

/// Where someone is going: an event's place, or a place chosen on the map.
class Destination {
  const Destination({required this.name, required this.point, this.place, this.event});
  final String name;
  final ({double lat, double lng}) point;
  final Place? place;
  final Event? event;
}

final destinationProvider = Provider.autoDispose.family<AsyncValue<Destination?>, ({String? eventId, String? placeId, String lang})>((ref, a) {
  if (a.eventId != null) {
    return ref.watch(eventProvider(a.eventId!)).whenData((e) => e.point == null ? null : Destination(name: e.booth?.name ?? e.place!.name(a.lang), point: e.point!, place: e.place, event: e));
  }
  return ref.watch(placesProvider).whenData((all) {
    final p = all.where((p) => p.id == a.placeId).firstOrNull;
    return p == null ? null : Destination(name: p.name(a.lang), point: (lat: p.lat, lng: p.lng), place: p);
  });
});

/// Choose where you start, then see every step with its picture.
class DirectionsScreen extends ConsumerStatefulWidget {
  const DirectionsScreen({super.key, this.eventId, this.placeId});
  final String? eventId, placeId;
  @override
  ConsumerState<DirectionsScreen> createState() => _DirectionsScreenState();
}

class _DirectionsScreenState extends ConsumerState<DirectionsScreen> {
  StartPoint? _start;
  bool _stepFree = false;

  @override
  Widget build(BuildContext context) {
    final provider = destinationProvider((eventId: widget.eventId, placeId: widget.placeId, lang: context.lang));
    void retry() {
      ref.invalidate(placesProvider);
      if (widget.eventId != null) ref.invalidate(eventProvider(widget.eventId!));
    }

    final value = ref.watch(provider);
    if (value.value == null) {
      return Scaffold(
        body: Column(children: [
          PageHeader(title: context.l.directions),
          Expanded(child: AsyncView(value: value, onRetry: retry, builder: (_) => EmptyState(icon: Icons.wrong_location_outlined, title: context.l.noPlaceYet))),
        ]),
      );
    }
    final to = value.value!, p = to.place;
    if (p == null) return _page(to, const WalkRoutes([]));
    final ids = (p.id, p.parent?.id), routes = ref.watch(routesProvider(ids));
    // Without a connection and without a saved copy, the map still helps.
    return routes.isLoading && !routes.hasValue ? Scaffold(body: Column(children: [PageHeader(title: context.l.wayTo(to.name)), const Expanded(child: LoadingState())])) : _page(to, routes.value ?? const WalkRoutes([]));
  }

  Widget _page(Destination to, WalkRoutes routes) {
    final l = context.l, lang = context.lang, c = context.colors, p = to.place;
    final start = routes.starts.contains(_start) ? _start! : routes.starts.firstOrNull;
    final canChoose = start != null && routes.hasStepFree(start) && routes.hasStairs(start);
    final free = start != null && routes.hasStepFree(start) && (_stepFree || !routes.hasStairs(start));
    final steps = start == null ? const <RouteStep>[] : routes.from(start, stepFree: free), minutes = walkMinutes(steps);
    final near = p?.parent?.name(lang) ?? p?.name(lang) ?? to.name;
    void google() => openDirections(context, ref, to.point);
    final googleButton = OutlinedButton(onPressed: google, child: Text(l.googleMaps, textAlign: TextAlign.center));

    return Scaffold(
      body: Column(children: [
        PageHeader(title: l.wayTo(to.name), sub: minutes == null ? (p?.parent == null ? null : near) : l.walkMinutes(near, minutes)),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.lg), children: [
            if (steps.isEmpty) ..._withoutSteps(to) else ...[
              Text(l.whereFrom, style: context.text.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: Space.sm),
              Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [
                for (final s in routes.starts)
                  ChoiceChip(label: Text(switch (s) { StartPoint.gate => l.fromGate, StartPoint.faculty => l.fromFaculty, StartPoint.parking => l.fromParking }), selected: s == start, onSelected: (_) => setState(() => _start = s)),
              ]),
              const SizedBox(height: 14),
              for (final (i, s) in steps.indexed) _StepRow(s, isLast: i == steps.length - 1),
              if (canChoose) SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.stepFree, style: context.text.titleMedium), value: _stepFree, onChanged: (v) => setState(() => _stepFree = v)),
              if (!canChoose && free) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Text(l.stepFree, style: context.text.bodyMedium!.copyWith(color: c.muted))),
              if (p != null) ..._inside(p, written: routes.toBuilding),
              if (steps.any((s) => !s.isVerified)) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Notice(l.stepsUnverified, icon: Icons.report_gmailerrorred_rounded, tone: Tone.warning)),
            ],
          ]),
        ),
        const OfflineBanner(),
      ]),
      bottomNavigationBar: BottomAction(
        child: steps.isEmpty
            ? BusyButton(label: l.googleMaps, icon: Icons.open_in_new_rounded, onPressed: () => openDirections(context, ref, to.point))
            : ButtonPair(
                firstFlex: 3, secondFlex: 2,
                first: BusyButton(
                  key: const Key('start-walking'), label: l.startWalking, icon: GateIcon.walk,
                  onPressed: () => context.push('${widget.eventId != null ? '/event/${widget.eventId}' : '/place/${widget.placeId}'}/directions/walk?from=${start!.name}${free ? '&stepFree=1' : ''}'),
                ),
                second: googleButton,
              ),
      ),
    );
  }

  /// No route yet: what the building's page says, and where it is.
  List<Widget> _withoutSteps(Destination to) {
    final l = context.l, at = LatLng(to.point.lat, to.point.lng);
    return [
      Notice(l.noStepsUseMap, icon: Icons.map_outlined),
      const SizedBox(height: Space.lg),
      ClipRRect(
        borderRadius: Corner.large,
        child: SizedBox(
          height: 260,
          child: Semantics(
            label: to.name, image: true,
            child: ExcludeSemantics(
              child: FlutterMap(
                options: MapOptions(initialCenter: at, initialZoom: 17, interactionOptions: const InteractionOptions(flags: InteractiveFlag.none), backgroundColor: context.colors.soft),
                children: [
                  ref.watch(mapTilesProvider)(),
                  MarkerLayer(markers: [Marker(point: at, width: 48, height: 48, alignment: Alignment.topCenter, child: Icon(Icons.location_on_rounded, size: 48, color: AppColors.light.primary))]),
                  const MapCredit(),
                ],
              ),
            ),
          ),
        ),
      ),
      if (to.place != null) ..._inside(to.place!, written: true),
    ];
  }

  /// The place itself: its photo, and what is written about finding it.
  List<Widget> _inside(Place p, {required bool written}) {
    final l = context.l, lines = written ? p.steps(context.lang) : const <String>[];
    return [
      if (lines.isNotEmpty) SectionTitle(l.howToFind) else if (p.photoUrl != null) const SizedBox(height: Space.lg),
      if (written && p.floor != null) Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: Text([p.name(context.lang), l.floor(p.floor!)].join(context.comma), style: context.text.titleMedium)),
      if (p.photoUrl != null) Padding(padding: const EdgeInsets.only(bottom: Space.md), child: Semantics(label: p.name(context.lang), image: true, child: PlaceArt(PlaceKind.door, photo: p.photoUrl, width: 132, height: 156))),
      for (final (i, s) in lines.indexed)
        Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: MergeSemantics(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${i + 1}', style: context.text.titleMedium), const SizedBox(width: Space.md), Expanded(child: Text(s, style: context.text.bodyLarge))]))),
      if (written && !p.isVerified) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Notice(l.placeUnverified, icon: Icons.report_gmailerrorred_rounded, tone: Tone.warning)),
    ];
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow(this.step, {required this.isLast});
  final RouteStep step;
  final bool isLast;
  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Stack(children: [
          if (!isLast) PositionedDirectional(start: 27, top: 72, bottom: 0, child: Container(width: 2, color: context.colors.line)),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 14),
            child: Row(crossAxisAlignment: context.largeText ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [
              PlaceArt(PlaceKind.values.byName(step.picture.name), photo: step.photoUrl),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(step.title(context.lang), style: context.text.titleMedium),
                if (step.text(context.lang).isNotEmpty) Text(step.text(context.lang), style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
              ])),
            ]),
          ),
        ]),
      );
}
