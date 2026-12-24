import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/layout.dart';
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
      body: Column(children: [
        PageHeader(title: event?.title(context.lang) ?? l.liveCheckIn, sub: event == null ? null : l.checkInHours(context.dates.range(event.checkInOpensAt, event.checkInClosesAt))),
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            // As large as the phone allows, so it scans from further away.
            final size = [box.maxWidth - Space.edge * 2, box.maxHeight - 150, 560.0].reduce((a, b) => a < b ? a : b).clamp(220.0, 560.0);
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  SizedBox.square(
                    dimension: size,
                    child: _error != null && (_token == null || expired)
                        ? ErrorState(error: _error!, onRetry: _refresh)
                        : _token == null
                            ? Center(child: CircularProgressIndicator(semanticsLabel: l.loading))
                            : Semantics(
                                label: l.qrLabel, image: true,
                                child: ExcludeSemantics(
                                  // Always dark on white: scanners need it in dark mode too.
                                  child: Container(padding: const EdgeInsets.all(Space.lg), decoration: BoxDecoration(color: AppColors.light.surface, borderRadius: Corner.medium), child: QrImageView(key: const Key('qr'), data: _token!.value, padding: EdgeInsets.zero)),
                                ),
                              ),
                  ),
                  const SizedBox(height: Space.md),
                  _Count(count: count, capacity: event?.capacity),
                ]),
              ),
            );
          }),
        ),
      ]),
      bottomNavigationBar: BottomAction(
        child: OutlinedButton.icon(onPressed: event == null ? null : () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _ManualSheet(event)), icon: const Icon(Icons.person_add_alt_rounded), label: Text(l.manualCheckIn)),
      ),
    );
  }
}

/// The number changes at once on screen. A screen reader hears it at most every
/// 30 seconds, or a full hall would never let it finish.
class _Count extends StatefulWidget {
  const _Count({required this.count, this.capacity});
  final int? count, capacity;
  @override
  State<_Count> createState() => _CountState();
}

class _CountState extends State<_Count> {
  Timer? _timer;
  int? _spoken;

  @override
  void didUpdateWidget(_Count old) {
    super.didUpdateWidget(old);
    if (widget.count == _spoken) return;
    if (_spoken == null) {
      _spoken = widget.count;
    } else {
      _timer ??= Timer(const Duration(seconds: 30), () {
        _timer = null;
        if (mounted) setState(() => _spoken = widget.count);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, n = widget.count, cap = widget.capacity;
    String said(int n) => cap == null ? l.checkedInCount(n) : '${l.checkedInCount(n)} ${l.ofCapacity(cap)}';
    return Semantics(
      liveRegion: true, label: _spoken == null && n == null ? l.loading : said(_spoken ?? n!), excludeSemantics: true,
      child: Column(children: [
        Text(n == null ? '…' : '$n', key: const Key('count'), style: context.text.displayLarge),
        Text(cap == null ? l.cameWord : '${l.cameWord} ${l.outOf(cap)}', style: context.text.bodyLarge!.copyWith(color: context.colors.muted)),
      ]),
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
      padding: EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.edge + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _key,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, headingLevel: 1, container: true, child: Text(l.manualCheckIn, style: context.text.titleLarge)),
          Text(l.manualNote, style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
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
