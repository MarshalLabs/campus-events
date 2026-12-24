import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../registration/presentation/providers.dart';
import '../domain/event.dart';
import 'event_labels.dart';

/// One event in a list: its picture, when and where, who runs it, and at most one status.
class EventCard extends ConsumerWidget {
  const EventCard(this.event, {super.key, this.showDate = false, this.tag, this.quiet, this.onTap, this.padding});
  final Event event;
  final bool showDate;

  /// Replaces the student's status, in the Club and Admin lists.
  final Widget? tag;

  /// Replaces the club's name.
  final String? quiet;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = event, d = context.dates;
    final mine = tag != null ? null : ref.watch(myEventsProvider).value?.where((m) => m.event.id == e.id).firstOrNull;
    final when = showDate ? '${d.near(e.startsAt, ref.watch(clockProvider))}${context.comma}${d.time(e.startsAt)}' : d.time(e.startsAt);
    return PictureRow(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 6), picture: EventArt.of(e), title: e.title(context.lang),
      line: [when, if (e.placeName(context.lang).isNotEmpty) e.placeName(context.lang)].join(context.comma), quiet: quiet ?? e.club.name(context.lang),
      status: tag ?? markTag(context.l, eventMark(e, registration: mine?.status, attended: mine?.attended ?? false, now: ref.watch(clockProvider))),
      onTap: onTap ?? () => context.push('/event/${e.id}'),
    );
  }
}
