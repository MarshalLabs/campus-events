import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../domain/external_event.dart';

/// One event outside the university, in the same shape as a campus event.
class ExternalCard extends ConsumerWidget {
  const ExternalCard(this.event, {super.key, this.onTap, this.quiet, this.tag});
  final ExternalEvent event;
  final VoidCallback? onTap;
  final String? quiet;
  final Widget? tag;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, e = event, now = ref.watch(clockProvider), closed = e.registrationClosed(now), days = e.daysLeft(now);
    return PictureRow(
      padding: const EdgeInsets.symmetric(vertical: 6), picture: EventArt(externalArt(e.type)), title: e.title(context.lang),
      line: [context.dates.date(e.startsAt), e.isOnline ? l.online : [e.place, e.city].nonNulls.join(context.comma)].join(context.comma),
      quiet: quiet ?? [e.organizer, if (!closed && days > 3) l.daysLeft(days), if (e.isFree) l.free].join(context.comma),
      status: tag ?? (closed ? StatusTag(l.registrationClosed, tone: Tone.danger) : days <= 3 ? Semantics(label: l.daysLeft(days), excludeSemantics: true, child: StatusTag(l.daysLeftShort(days), tone: Tone.warning)) : null),
      onTap: onTap ?? () => context.push('/external/${e.id}'),
    );
  }
}
