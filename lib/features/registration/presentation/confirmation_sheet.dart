import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../events/domain/event.dart';
import '../../notifications/presentation/providers.dart';
import '../domain/registration.dart';

Future<void> showConfirmation(BuildContext context, Event e, RegistrationStatus status) =>
    // No drag handle, so TalkBack starts at the result and not at "Close".
    showModalBottomSheet(context: context, isScrollControlled: true, showDragHandle: false, useSafeArea: true, builder: (_) => ConfirmationSheet(event: e, status: status));

class ConfirmationSheet extends ConsumerStatefulWidget {
  const ConfirmationSheet({super.key, required this.event, required this.status});
  final Event event;
  final RegistrationStatus status;
  @override
  ConsumerState<ConfirmationSheet> createState() => _ConfirmationSheetState();
}

class _ConfirmationSheetState extends ConsumerState<ConfirmationSheet> {
  static const _askedKey = 'asked_notifications';
  late bool _ask = !(ref.read(prefsProvider).getBool(_askedKey) ?? false);

  /// Asked once, after the first registration, when the reason is clear.
  Future<void> _allow() async {
    await ref.read(prefsProvider).setBool(_askedKey, true);
    final ok = await ref.read(pushProvider).askPermission();
    if (!mounted) return;
    setState(() => _ask = false);
    context.say(ok ? context.l.notificationsOn : context.l.notificationsOff);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, d = context.dates, e = widget.event, ok = widget.status == RegistrationStatus.registered;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.xxl, Space.xl, Space.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Icon(ok ? Icons.check_circle_rounded : Icons.hourglass_empty_rounded, size: 48, color: ok ? context.colors.success : context.colors.warning),
        const SizedBox(height: Space.md),
        Semantics(header: true, headingLevel: 1, liveRegion: true, container: true, child: Text(ok ? l.youAreRegistered : l.youAreWaitlisted, style: context.text.headlineSmall, textAlign: TextAlign.center)),
        const SizedBox(height: Space.sm),
        Text('${e.title(context.lang)}\n${d.date(e.startsAt)}${context.comma}${d.time(e.startsAt)}', style: context.text.bodyLarge, textAlign: TextAlign.center),
        if (!ok) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Text(l.waitlistNote, textAlign: TextAlign.center)),
        const SizedBox(height: Space.lg),
        if (_ask) ...[
          Notice(l.whyNotifications, icon: Icons.notifications_outlined),
          const SizedBox(height: Space.md),
          BusyButton(label: l.allowNotifications, onPressed: _allow),
          TextButton(onPressed: () => setState(() => _ask = false), child: Text(l.notNow)),
        ] else ...[
          FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.done)),
          TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.go('/my');
              },
              child: Text(l.tabMyEvents)),
        ],
      ]),
    );
  }
}
