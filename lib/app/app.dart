import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/brand.dart';
import '../core/providers.dart';
import '../core/router/router.dart';
import '../core/theme/theme.dart';
import '../features/auth/presentation/providers.dart';
import '../features/notifications/presentation/providers.dart';
import '../l10n/l10n.dart';

class CampusEventsApp extends ConsumerWidget {
  const CampusEventsApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    // Notifications start with the session, and a tapped one opens its screen.
    ref.listen(userIdProvider, (before, now) {
      if (now.value != null && now.value != before?.value) ref.read(pushProvider).start(onOpen: (route) => router.push(route)).ignore();
    });
    return MaterialApp.router(
      title: Brand.appName, debugShowCheckedModeBanner: false, routerConfig: router,
      theme: buildTheme(Brightness.light), darkTheme: buildTheme(Brightness.dark),
      locale: Locale(ref.watch(localeProvider)), supportedLocales: L10n.supportedLocales, localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
    );
  }
}
