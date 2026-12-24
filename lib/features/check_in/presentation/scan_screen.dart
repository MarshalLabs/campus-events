import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/failure_text.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../events/presentation/providers.dart';
import '../../points/presentation/providers.dart';
import '../../registration/presentation/providers.dart';
import '../domain/check_in.dart';
import 'providers.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});
  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  bool _busy = false;
  CheckInResult? _result;
  Object? _error;
  DateTime? _doneAt;

  /// Kept for the next scan: the code may expire while the phone finds its position.
  ({double lat, double lng})? _at;

  Future<void> _onCode(String code) async {
    if (_busy || _result != null || _error != null) return;
    setState(() => _busy = true);
    // The student may go back before the server answers. Home must still hear about it.
    final repo = ref.read(checkInRepositoryProvider), box = ProviderScope.containerOf(context, listen: false);
    try {
      CheckInResult r;
      try {
        r = await repo.scan(code, lat: _at?.lat, lng: _at?.lng);
      } on Failure catch (f) {
        if (f.kind != FailureKind.locationRequired || !mounted) rethrow;
        // Only events that check distance get here. Say why before asking.
        if (!await confirm(context, title: context.l.locationNeededTitle, body: context.l.locationNeededBody, yes: context.l.continueAction)) rethrow;
        final p = await ref.read(positionProvider)();
        if (p == null) rethrow;
        _at = p;
        r = await repo.scan(code, lat: p.lat, lng: p.lng);
      }
      refreshEventIn(box, r.eventId);
      box.invalidate(activitiesProvider);
      HapticFeedback.mediumImpact().ignore(); // The result never waits for the vibration.
      if (mounted) {
        setState(() {
          _result = r;
          _doneAt = ref.read(clockProvider);
        });
      }
    } catch (e) {
      if (e is Failure && e.kind == FailureKind.alreadyCheckedIn) {
        box.invalidate(eventProvider);
        box.invalidate(myEventsProvider);
        box.invalidate(activitiesProvider);
      }
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.colors;
    if (_result case final r?) return _Result(result: r, at: _doneAt!);
    if (_error case final e?) {
      if (e is Failure && e.kind == FailureKind.alreadyCheckedIn) return _Result(note: failureText(l, e));
      return Scaffold(
        body: Column(children: [
          PageHeader(title: l.checkIn),
          Expanded(child: Semantics(liveRegion: true, child: EmptyState(icon: Icons.error_outline_rounded, title: l.checkInFailed, body: failureText(l, e)))),
        ]),
        bottomNavigationBar: BottomAction(note: l.askOrganizer, child: FilledButton(onPressed: () => setState(() => _error = null), child: Text(l.scanAgain))),
      );
    }
    return Scaffold(
      body: Column(children: [
        PageHeader(title: l.checkIn),
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            ref.watch(scannerProvider)(_onCode),
            const Center(child: ExcludeSemantics(child: _Aim())),
            if (_busy) ColoredBox(color: c.background, child: Center(child: CircularProgressIndicator(semanticsLabel: l.loading))),
          ]),
        ),
        Padding(padding: const EdgeInsets.all(Space.xl), child: Text(l.scanHelp, style: context.text.bodyLarge, textAlign: TextAlign.center)),
      ]),
    );
  }
}

/// Four white corners around the code.
class _Aim extends StatelessWidget {
  const _Aim();
  @override
  Widget build(BuildContext context) => Container(width: 250, height: 250, decoration: BoxDecoration(border: Border.all(color: AppColors.onNight, width: 4), borderRadius: Corner.large));
}

/// The end of a check-in: a gate with the points in it. The same page answers a
/// second scan, without points.
class _Result extends ConsumerWidget {
  const _Result({this.result, this.at, this.note});
  final CheckInResult? result;
  final DateTime? at;
  final String? note;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, r = result, place = r == null ? null : ref.watch(eventProvider(r.eventId)).value?.placeName(context.lang);
    final white = context.text.bodyLarge!.copyWith(color: AppColors.onNight);
    return OnDark(
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: Space.xl),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ExcludeSemantics(child: _RisingArch(points: r?.points)),
                const SizedBox(height: 28),
                Semantics(
                  liveRegion: true, container: true,
                  child: MergeSemantics(
                    child: Column(children: [
                      Text(r == null ? l.alreadyIn : l.checkedIn, style: context.text.displayMedium!.copyWith(color: AppColors.onNight), textAlign: TextAlign.center),
                      if (r != null) ...[
                        const SizedBox(height: Space.xs),
                        Text(r.title(context.lang), style: white.copyWith(fontSize: 18, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                        Text([l.timeLine(context.dates.time(at!)), if (place?.isNotEmpty ?? false) place!].join(context.comma), style: white.copyWith(color: AppColors.onNightMuted), textAlign: TextAlign.center),
                        Semantics(label: '${l.pointsCount(r.points)}${context.comma}${l.recordedInApp}'),
                      ],
                    ]),
                  ),
                ),
                const SizedBox(height: Space.lg),
                Text(note ?? '${l.checkedInNote}\n${l.signPaperToo}', style: context.text.bodyMedium!.copyWith(color: AppColors.onNightMuted), textAlign: TextAlign.center),
              ]),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(Space.edge, Space.sm, Space.edge, Space.lg),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CardButton(label: l.done, onPressed: () => context.canPop() ? context.pop() : context.go('/home')),
            TextButton(key: const Key('to-activities'), style: TextButton.styleFrom(foregroundColor: AppColors.onNight), onPressed: () => context.go('/my?show=attended'), child: Text(l.showMyEvents)),
          ]),
        ),
      ),
    );
  }
}

/// Rises once, unless the phone asks for less movement.
class _RisingArch extends StatelessWidget {
  const _RisingArch({this.points});
  final int? points;
  @override
  Widget build(BuildContext context) {
    final room = MediaQuery.sizeOf(context).height, height = room < 760 ? 220.0 : 300.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: context.still ? 1 : 0, end: 1), duration: context.still ? Duration.zero : Motion.normal, curve: Curves.easeOut,
      builder: (_, v, child) => Transform.translate(offset: Offset(0, 40 * (1 - v)), child: Opacity(opacity: v, child: child)),
      child: Arch(
        width: height * 236 / 300, height: height, foot: Corner.footLarge,
        child: ColoredBox(
          color: AppColors.onNight,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: MediaQuery.withNoTextScaling(
              child: Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Column(children: [
                  LineIcon(GateIcon.check, size: 104, weight: 2.4, color: AppColors.light.primary),
                  if (points != null) ...[
                    Text('+$points', textDirection: TextDirection.ltr, style: context.text.displayLarge!.copyWith(fontSize: 64, height: 1.1, color: AppColors.night)),
                    Text(context.l.pointsWord(points!), style: context.text.bodyLarge!.copyWith(fontSize: 18, color: AppColors.night)),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
