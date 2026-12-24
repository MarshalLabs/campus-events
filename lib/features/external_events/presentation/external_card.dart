import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../domain/external_event.dart';
import 'external_labels.dart';

class ExternalCard extends ConsumerWidget {
  const ExternalCard(this.event, {super.key, this.showOrigin = false, this.onTap});
  final ExternalEvent event;
  final bool showOrigin;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, e = event, now = ref.watch(clockProvider), closed = e.registrationClosed(now), days = e.daysLeft(now);
    final muted = context.text.bodySmall!.copyWith(color: context.colors.muted);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Padding(
          padding: const EdgeInsets.only(top: Space.md),
          child: Panel(
            padding: EdgeInsets.zero,
            child: InkWell(
              onTap: onTap ?? () => context.push('/external/${e.id}'),
              child: Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.title(context.lang), style: context.text.titleMedium),
                  Text(l.byOrganizer(e.organizer), style: muted),
                  const SizedBox(height: Space.xs),
                  Text(context.dates.date(e.startsAt), style: context.text.bodyMedium),
                  Text(e.isOnline ? l.online : [e.place, e.city].nonNulls.join(context.comma), style: context.text.bodyMedium),
                  const SizedBox(height: Space.sm),
                  Wrap(spacing: Space.sm, runSpacing: Space.xs, children: [
                    if (showOrigin) StatusTag(l.outsideAsu, icon: Icons.public_rounded),
                    StatusTag(externalTypeLabel(l, e.type), icon: Icons.label_outline_rounded),
                    if (closed) StatusTag(l.registrationClosed, icon: Icons.lock_clock_outlined, tone: Tone.danger) else StatusTag(l.daysLeft(days), icon: Icons.timer_outlined, tone: days <= 3 ? Tone.warning : Tone.neutral),
                    if (e.isFree) StatusTag(l.free, icon: Icons.money_off_rounded, tone: Tone.success),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
