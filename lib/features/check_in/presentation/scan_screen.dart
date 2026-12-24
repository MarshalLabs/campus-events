import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_text.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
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

  /// Kept for the next scan: the code may expire while the phone finds its position.
  ({double lat, double lng})? _at;

  Future<void> _onCode(String code) async {
    if (_busy || _result != null || _error != null) return;
    setState(() => _busy = true);
    final repo = ref.read(checkInRepositoryProvider);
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
      refreshEvent(ref, r.eventId);
      ref.invalidate(activitiesProvider);
      HapticFeedback.mediumImpact().ignore(); // The result never waits for the vibration.
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.colors;
    if (_result case final r?) return _Success(result: r);
    if (_error case final e?) {
      final already = e is Failure && e.kind == FailureKind.alreadyCheckedIn;
      return Scaffold(
        appBar: AppBar(title: Text(l.checkIn)),
        body: Semantics(liveRegion: true, child: EmptyState(icon: already ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded, title: already ? l.alreadyIn : l.checkInFailed, body: failureText(l, e))),
        bottomNavigationBar: BottomAction(
            note: already ? null : l.askOrganizer,
            child: already ? FilledButton(onPressed: () => context.pushReplacement('/activities'), child: Text(l.myActivities)) : FilledButton(onPressed: () => setState(() => _error = null), child: Text(l.scanAgain))),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.checkIn)),
      body: Column(children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            ref.watch(scannerProvider)(_onCode),
            Center(child: ExcludeSemantics(child: Container(width: 240, height: 240, decoration: BoxDecoration(border: Border.all(color: c.accent, width: 4), borderRadius: Corner.large)))),
            if (_busy) ColoredBox(color: c.background, child: Center(child: CircularProgressIndicator(semanticsLabel: l.loading))),
          ]),
        ),
        Padding(padding: const EdgeInsets.all(Space.xl), child: Text(l.scanHelp, style: context.text.bodyLarge, textAlign: TextAlign.center)),
      ]),
    );
  }
}

class _Success extends StatelessWidget {
  const _Success({required this.result});
  final CheckInResult result;
  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.colors;
    return OnHeader(child: Scaffold(
      backgroundColor: c.header,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.xl),
            child: Semantics(
              liveRegion: true,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.check_circle_rounded, size: 88, color: c.accent),
                const SizedBox(height: Space.lg),
                Text(l.checkedIn, style: context.text.headlineMedium!.copyWith(color: c.onHeader), textAlign: TextAlign.center),
                const SizedBox(height: Space.sm),
                Text(result.title(context.lang), style: context.text.titleMedium!.copyWith(color: c.onHeader), textAlign: TextAlign.center),
                const SizedBox(height: Space.sm),
                Text('${l.pointsCount(result.points)} · ${l.recordedInApp}', style: context.text.bodyLarge!.copyWith(color: c.onHeaderMuted), textAlign: TextAlign.center),
                const SizedBox(height: Space.lg),
                Text(l.signPaperToo, style: context.text.bodyMedium!.copyWith(color: c.onHeaderMuted), textAlign: TextAlign.center),
              ]),
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomAction(child: FilledButton(key: const Key('to-activities'), onPressed: () => context.pushReplacement('/activities'), child: Text(l.myActivities))),
    ));
  }
}
