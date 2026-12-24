import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import 'providers.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    if (profile.hasError && !profile.isLoading) {
      return Scaffold(body: SafeArea(child: ErrorState(error: profile.error!, onRetry: () => ref.invalidate(profileProvider))));
    }
    return OnHeader(child: Scaffold(
      backgroundColor: context.colors.header,
      body: const SafeArea(child: Padding(padding: EdgeInsets.all(Space.xl), child: Align(alignment: AlignmentDirectional.bottomStart, child: BrandMark(size: 88, onDark: true)))),
    ));
  }
}
