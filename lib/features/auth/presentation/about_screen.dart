import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/brand.dart';
import '../../../core/config/env.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => PlainPage(
        title: context.l.about,
        body: ListView(padding: const EdgeInsets.fromLTRB(Space.edge, Space.sm, Space.edge, Space.xl), children: [
          const BrandMark(),
          const SizedBox(height: Space.lg),
          Text(Brand.appName, style: context.text.headlineSmall),
          if (!Brand.approvedByUniversity) Padding(padding: const EdgeInsets.symmetric(vertical: Space.md), child: Notice(context.l.pilotNote)),
          Text(context.l.aboutBody, style: context.text.bodyLarge),
          const SizedBox(height: Space.lg),
          Text(context.l.mapCredit(ltr(Env.tileAttribution)), style: context.text.bodySmall),
          TextButton(onPressed: () => context.push('/privacy'), child: Text(context.l.privacyPolicy)),
          TextButton(onPressed: () => showLicensePage(context: context, applicationName: Brand.appName), child: Text(context.l.licenses)),
        ]),
      );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => PlainPage(
        title: context.l.privacyPolicy,
        body: FutureBuilder(
          future: rootBundle.loadString('assets/legal/privacy_${context.lang}.txt'),
          builder: (_, s) => !s.hasData
              ? const LoadingState()
              : ListView(padding: const EdgeInsets.fromLTRB(Space.edge, Space.sm, Space.edge, Space.xl), children: [
                  for (final block in s.data!.trim().split('\n\n'))
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.md),
                      child: block.startsWith('# ') ? Semantics(header: true, headingLevel: 2, container: true, child: Text(block.substring(2), style: context.text.titleMedium)) : Text(block, style: context.text.bodyLarge),
                    ),
                ]),
        ),
      );
}
