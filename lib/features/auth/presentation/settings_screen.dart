import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../notifications/presentation/providers.dart';
import '../domain/auth.dart';
import 'providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    if (!await confirm(context, title: l.deleteAccountTitle, body: l.deleteAccountBody, yes: l.deleteAccount, danger: true)) return;
    try {
      final auth = ref.read(authRepositoryProvider), prefs = ref.read(prefsProvider), id = ref.read(profileProvider).value?.id;
      await stopPush(ref);
      await auth.deleteAccount();
      // Event drafts and the last workspace are also theirs. Signing out keeps them.
      if (id != null) await Future.wait([for (final k in prefs.getKeys().where((k) => k.contains(id)).toList()) prefs.remove(k)]);
    } catch (e) {
      if (context.mounted) context.sayError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, p = ref.watch(profileProvider).value, theme = ref.watch(themeProvider);
    final faculty = (ref.watch(facultiesProvider).value ?? const <Faculty>[]).where((f) => f.id == p?.facultyId).firstOrNull;
    return PlainPage(
      title: l.settings,
      body: ListView(padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.huge), children: [
        LinkRow(icon: Icons.edit_outlined, label: l.editDetails, sub: [p?.fullName, faculty?.name(context.lang)].nonNulls.join(context.comma), onTap: () => context.push('/edit-details')),
        SectionTitle(l.language),
        _Choices<String>(
          value: context.lang, items: const [('ar', 'العربية'), ('en', 'English')],
          onChanged: (v) async {
            await ref.read(localeProvider.notifier).set(v);
            // Server messages use this language too. If it fails, the app itself still switches.
            await ref.read(authRepositoryProvider).saveProfile(locale: v).catchError((_) {});
          },
        ),
        SectionTitle(l.appearance),
        _Choices<Brightness?>(value: theme, items: [(null, l.themeSystem), (Brightness.light, l.themeLight), (Brightness.dark, l.themeDark)], onChanged: (v) => ref.read(themeProvider.notifier).set(v)),
        const SizedBox(height: Space.lg),
        LinkRow(icon: Icons.notifications_outlined, label: l.notificationSettings, onTap: () => context.push('/notification-settings')),
        LinkRow(icon: Icons.privacy_tip_outlined, label: l.privacyPolicy, onTap: () => context.push('/privacy')),
        LinkRow(icon: Icons.info_outline_rounded, label: l.about, onTap: () => context.push('/about')),
        SectionTitle(l.yourData),
        Text(l.yourDataBody, style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
        LinkRow(icon: Icons.delete_outline_rounded, label: l.deleteAccount, danger: true, onTap: () => _delete(context, ref)),
      ]),
    );
  }
}

class _Choices<T> extends StatelessWidget {
  const _Choices({required this.value, required this.items, required this.onChanged});
  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) => Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [for (final i in items) ChoiceChip(label: Text(i.$2), selected: i.$1 == value, onSelected: (_) => onChanged(i.$1))]);
}
