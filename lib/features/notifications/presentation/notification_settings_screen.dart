import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../domain/notifications.dart';
import 'providers.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    Future<void> save(NotificationSettings s) async {
      try {
        await ref.read(notificationsRepositoryProvider).saveSettings(s);
        ref.invalidate(notificationSettingsProvider);
      } catch (e) {
        if (context.mounted) context.sayError(e);
      }
    }

    return PlainPage(
      title: l.notificationSettings,
      body: AsyncView(
        value: ref.watch(notificationSettingsProvider), onRetry: () => ref.invalidate(notificationSettingsProvider),
        builder: (s) => ListView(padding: const EdgeInsets.fromLTRB(Space.edge, Space.sm, Space.edge, Space.xl), children: [
          SwitchListTile(title: Text(l.reminders), subtitle: Text(l.remindersHelp), value: s.reminders, onChanged: (v) => save(NotificationSettings(reminders: v, channelMessages: s.channelMessages))),
          SwitchListTile(title: Text(l.channelMessages), subtitle: Text(l.channelMessagesHelp), value: s.channelMessages, onChanged: (v) => save(NotificationSettings(reminders: s.reminders, channelMessages: v))),
          const SizedBox(height: Space.lg),
          Notice(l.alwaysInInbox),
          const SizedBox(height: Space.lg),
          BusyButton(
            label: l.allowNotifications, outlined: true,
            onPressed: () async {
              final ok = await ref.read(pushProvider).askPermission();
              if (context.mounted) context.say(ok ? l.notificationsOn : l.notificationsOff);
            },
          ),
        ]),
      ),
    );
  }
}
