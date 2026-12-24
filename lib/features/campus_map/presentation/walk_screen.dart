import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../check_in/presentation/providers.dart';
import '../../events/presentation/providers.dart';
import '../../registration/domain/registration.dart';
import '../../registration/presentation/providers.dart';
import '../domain/route.dart';
import 'directions.dart';
import 'directions_screen.dart';
import 'providers.dart';

/// One instruction at a time, to read while walking. The student moves to the
/// next step; the app never claims to know where they are.
class WalkScreen extends ConsumerStatefulWidget {
  const WalkScreen({super.key, this.eventId, this.placeId, required this.start, required this.stepFree});
  final String? eventId, placeId;
  final StartPoint start;
  final bool stepFree;
  @override
  ConsumerState<WalkScreen> createState() => _WalkScreenState();
}

class _WalkScreenState extends ConsumerState<WalkScreen> {
  int _i = 0;
  late final _keepAwake = ref.read(keepAwakeProvider);

  @override
  void initState() {
    super.initState();
    _keepAwake(true);
  }

  @override
  void dispose() {
    _keepAwake(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, lang = context.lang;
    final value = ref.watch(destinationProvider((eventId: widget.eventId, placeId: widget.placeId, lang: lang))), to = value.value, p = to?.place;
    final routes = p == null ? null : ref.watch(routesProvider((p.id, p.parent?.id)));
    final steps = routes?.value?.from(widget.start, stepFree: widget.stepFree) ?? const <RouteStep>[];
    if (to == null || steps.isEmpty) {
      final waiting = value.isLoading || (routes?.isLoading ?? false), error = value.error ?? routes?.error;
      void retry() {
        ref.invalidate(placesProvider);
        if (p != null) ref.invalidate(routesProvider((p.id, p.parent?.id)));
        if (widget.eventId != null) ref.invalidate(eventProvider(widget.eventId!));
      }

      return Scaffold(
        body: Column(children: [
          PageHeader(title: l.directions),
          Expanded(child: waiting ? const LoadingState() : error != null ? ErrorState(error: error, onRetry: retry) : EmptyState(icon: Icons.map_outlined, title: l.noSteps, action: OutlinedButton(onPressed: () => Navigator.maybePop(context), child: Text(l.back)))),
        ]),
      );
    }

    final i = _i.clamp(0, steps.length - 1), s = steps[i], isLast = i == steps.length - 1,
        // The route ends at the building, so the last step also says how to reach the hall.
        hall = isLast && routes!.value!.toBuilding ? p!.steps(lang) : const <String>[], e = to.event, now = ref.watch(clockProvider);
    final mine = e == null ? null : ref.watch(myEventsProvider).value?.where((m) => m.event.id == e.id).firstOrNull;
    final joined = mine?.status == RegistrationStatus.registered;
    final canCheckIn = e != null && !(mine?.attended ?? false) && e.checkInIsOpen(now) && (joined || e.allowsWalkIns);
    void next() => !isLast ? setState(() => _i = i + 1) : (canCheckIn ? context.pushReplacement('/scan') : Navigator.pop(context));
    void lost() => joined || (mine?.attended ?? false) ? context.push('/event/${e!.id}/channel') : openDirections(context, ref, to.point);

    return OnDark(
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.lg),
              child: Row(children: [
                CircleAction(icon: GateIcon.close, tooltip: l.closeSteps, background: AppColors.nightButton, foreground: AppColors.onNight, onPressed: () => Navigator.pop(context)),
                const SizedBox(width: 14),
                Expanded(
                  child: ExcludeSemantics(
                    child: Row(children: [
                      for (var k = 0; k < steps.length; k++)
                        Expanded(child: Container(height: 6, margin: EdgeInsetsDirectional.only(end: k == steps.length - 1 ? 0 : 6), decoration: BoxDecoration(color: k <= i ? AppColors.nightAccent : const Color(0xFF4A639A), borderRadius: BorderRadius.circular(3)))),
                    ]),
                  ),
                ),
                const SizedBox(width: 14),
                ExcludeSemantics(child: Text(l.stepOf(i + 1, steps.length), style: context.text.labelMedium!.copyWith(color: AppColors.onNight, fontSize: 15))),
              ]),
            ),
            Expanded(
              child: LayoutBuilder(builder: (context, box) {
                final height = context.largeText ? 170.0 : (box.maxHeight - 236).clamp(170.0, 396.0), width = height * 322 / 396;
                return SingleChildScrollView(
                  key: ValueKey(i), padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(children: [
                    PlaceArt(PlaceKind.values.byName(s.picture.name), photo: s.photoUrl, width: width, height: height, foot: Space.xl),
                    const SizedBox(height: Space.xl),
                    // Read out once when the step changes.
                    Semantics(
                      header: true, headingLevel: 1, liveRegion: true, container: true, excludeSemantics: true,
                      label: [l.stepOf(i + 1, steps.length), s.title(lang), s.text(lang), s.landmark(lang) ?? '', ...hall].where((t) => t.isNotEmpty).join('. '),
                      child: ExcludeSemantics(
                        child: Column(children: [
                          Text(s.title(lang), style: context.text.displaySmall!.copyWith(fontSize: 30, color: AppColors.onNight), textAlign: TextAlign.center),
                          if (s.text(lang).isNotEmpty) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Text(s.text(lang), style: context.text.bodyLarge!.copyWith(fontSize: 18, color: AppColors.onNight), textAlign: TextAlign.center)),
                          if (s.landmark(lang)?.isNotEmpty ?? false) Padding(padding: const EdgeInsets.only(top: Space.md), child: Text(s.landmark(lang)!, style: context.text.bodyLarge!.copyWith(color: AppColors.onNightMuted), textAlign: TextAlign.center)),
                          for (final h in hall) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Text(h, style: context.text.bodyLarge!.copyWith(fontSize: 18, color: AppColors.onNight), textAlign: TextAlign.center)),
                        ]),
                      ),
                    ),
                    TextButton(onPressed: lost, style: TextButton.styleFrom(foregroundColor: AppColors.onNight, textStyle: context.text.bodyMedium!.copyWith(decoration: TextDecoration.underline, decorationColor: AppColors.onNight)), child: Text(l.cantFind)),
                  ]),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.edge, Space.sm, Space.edge, Space.edge),
              child: ButtonPair(
                secondFlex: 2,
                first: CardButton(label: l.previousStep, strong: false, background: AppColors.nightButton, onPressed: i == 0 ? null : () => setState(() => _i = i - 1)),
                second: CardButton(key: const Key('next-step'), label: !isLast ? l.nextStep : (canCheckIn ? l.checkIn : l.done), onPressed: next),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
