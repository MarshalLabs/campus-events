import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';

import '../core/config/brand.dart';
import '../core/format/arabic_material.dart';
import '../core/providers.dart';
import '../core/router/router.dart';
import '../core/theme/theme.dart';
import '../features/auth/domain/auth.dart';
import '../features/auth/presentation/providers.dart';
import '../features/notifications/presentation/providers.dart';
import '../features/workspace/workspace.dart';
import '../l10n/l10n.dart';

/// Starts the app again, with empty state, whenever the signed-in person changes.
/// Nothing one person loaded can then appear for the next one on the same phone.
class PerUserApp extends StatefulWidget {
  const PerUserApp({super.key, required this.auth, required this.overrides, required this.onSignedOut});
  final AuthRepository auth;
  final List<Override> overrides;
  final VoidCallback onSignedOut;
  @override
  State<PerUserApp> createState() => _PerUserAppState();
}

class _PerUserAppState extends State<PerUserApp> {
  late String? _user = widget.auth.userId;
  late final StreamSubscription<String?> _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.auth.watchUserId().listen((id) {
      if (id == null) widget.onSignedOut();
      if (id != _user && mounted) setState(() => _user = id);
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  @override
  // Failed reads show a "Try again" button instead of retrying in the background.
  Widget build(BuildContext context) => ProviderScope(key: ValueKey(_user), retry: (_, _) => null, overrides: widget.overrides, child: const CampusEventsApp());
}

class CampusEventsApp extends ConsumerWidget {
  const CampusEventsApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    // Notifications start with the session, and a tapped one opens its screen.
    ref.listen(userIdProvider, (before, now) {
      if (now.value != null && now.value != before?.value) ref.read(pushProvider).start(onOpen: (route) => ref.read(linkOpenerProvider)(router, route)).ignore();
    });
    return MaterialApp.router(
      title: Brand.appName, debugShowCheckedModeBanner: false, routerConfig: router,
      themeMode: switch (ref.watch(themeProvider)) { Brightness.light => ThemeMode.light, Brightness.dark => ThemeMode.dark, null => ThemeMode.system },
      theme: buildTheme(Brightness.light), darkTheme: buildTheme(Brightness.dark),
      locale: Locale(ref.watch(localeProvider)), supportedLocales: L10n.supportedLocales, localizationsDelegates: const [L10n.delegate, ArabicMaterial(), ...GlobalMaterialLocalizations.delegates],
    );
  }
}
