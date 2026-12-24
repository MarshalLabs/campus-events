import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/auth.dart' show normalizeDigits;
import '../../events/domain/event.dart';
import '../../events/presentation/providers.dart';
import '../domain/check_in.dart';
import 'providers.dart';

/// Shown on the organizer's phone at the door. The code changes every 30 seconds.
class LiveCheckInScreen extends ConsumerStatefulWidget {
  const LiveCheckInScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<LiveCheckInScreen> createState() => _LiveCheckInScreenState();
}

class _LiveCheckInScreenState extends ConsumerState<LiveCheckInScreen> {
  static const every = Duration(seconds: 30);
  CheckInToken? _token;
  Object? _error;
  Timer? _timer;
  late final _keepAwake = ref.read(keepAwakeProvider);

  @override
  void initState() {
    super.initState();
    _keepAwake(true);
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _keepAwake(false);
    super.dispose();
  }

  Future<void> _refresh() async {
    _timer?.cancel();
    try {
      final t = await ref.read(checkInRepositoryProvider).token(widget.eventId);
      if (!mounted) return;
      setState(() {
        _token = t;
        _error = null;
      });
      _timer = Timer(every, _refresh);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
      _timer = Timer(const Duration(seconds: 5), _refresh); // Comes back by itself when the network does.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, event = ref.watch(eventProvider(widget.eventId)).value;
    final count = ref.watch(checkInCountProvider(widget.eventId)).value;
    final expired = _token != null && !_token!.expiresAt.isAfter(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text(l.liveCheckIn)),
      body: ListView(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xxl), children: [
        if (event != null) ...[
          Text(event.title(context.lang), style: context.text.titleLarge, textAlign: TextAlign.center),
          Text(l.checkInHours(context.dates.range(event.checkInOpensAt, event.checkInClosesAt)), style: context.text.bodySmall!.copyWith(color: context.colors.muted), textAlign: TextAlign.center),
        ],
        const SizedBox(height: Space.lg),
        if (_error != null && (_token == null || expired))
          SizedBox(height: 280, child: ErrorState(error: _error!, onRetry: _refresh))
        else if (_token == null)
          SizedBox(height: 280, child: Center(child: CircularProgressIndicator(semanticsLabel: l.loading)))
        else
          Center(
            child: Semantics(
              label: l.qrLabel, image: true,
              child: ExcludeSemantics(
                // Always dark on white: scanners need it in dark mode too.
                child: Container(padding: const EdgeInsets.all(Space.lg), decoration: BoxDecoration(color: AppColors.light.surface, borderRadius: Corner.medium), child: QrImageView(key: const Key('qr'), data: _token!.value, size: 260, padding: EdgeInsets.zero)),
              ),
            ),
          ),
        const SizedBox(height: Space.md),
        Text(l.qrChanges, style: context.text.bodyMedium!.copyWith(color: context.colors.muted), textAlign: TextAlign.center),
        const SizedBox(height: Space.lg),
        Semantics(liveRegion: true, child: Text(count == null ? '…' : l.checkedInCount(count), style: context.text.headlineMedium, textAlign: TextAlign.center)),
        if (event?.capacity != null) Text(l.ofCapacity(event!.capacity!), textAlign: TextAlign.center, style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
      ]),
      bottomNavigationBar: BottomAction(
        note: l.manualNote,
        child: OutlinedButton.icon(onPressed: event == null ? null : () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _ManualSheet(event)), icon: const Icon(Icons.person_add_alt_rounded), label: Text(l.manualCheckIn)),
      ),
    );
  }
}

class _ManualSheet extends ConsumerStatefulWidget {
  const _ManualSheet(this.event);
  final Event event;
  @override
  ConsumerState<_ManualSheet> createState() => _ManualSheetState();
}

class _ManualSheetState extends ConsumerState<_ManualSheet> {
  final _key = GlobalKey<FormState>(), _number = TextEditingController(), _reason = TextEditingController();
  @override
  void dispose() {
    _number.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _key,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.manualCheckIn, style: context.text.titleLarge),
          FormText(controller: _number, label: l.studentNumber, type: TextInputType.number, ltrText: true, max: 20),
          FormText(controller: _reason, label: l.reason, help: l.manualReasonHelp, max: 300),
          const SizedBox(height: Space.lg),
          BusyButton(
            label: l.checkInStudent,
            onPressed: () async {
              if (!_key.currentState!.validate()) return;
              await ref.read(checkInRepositoryProvider).manual(widget.event.id, normalizeDigits(_number.text.trim()), _reason.text.trim());
              if (!context.mounted) return;
              context.say(l.studentCheckedIn);
              Navigator.pop(context);
            },
          ),
        ]),
      ),
    );
  }
}
