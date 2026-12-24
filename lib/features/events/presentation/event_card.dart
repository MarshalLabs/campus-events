import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../domain/event.dart';

/// One event on the day's timetable: the time stands on a rail at the start,
/// like a lecture schedule, and the details sit beside it.
class EventCard extends ConsumerWidget {
  const EventCard(this.event, {super.key, this.showDate = false, this.tag, this.onTap});
  final Event event;
  final bool showDate;
  final Widget? tag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = event, l = context.l, c = context.colors, d = context.dates, live = e.isLive(ref.watch(clockProvider));
    final time = d.time(e.startsAt);
    final dateLine = showDate ? d.date(e.startsAt) : null;
    final small = context.text.bodySmall!.copyWith(color: c.muted);
    Widget line(IconData i, String t) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.only(top: 2), child: Icon(i, size: 15, color: c.muted)), const SizedBox(width: Space.xs), Expanded(child: Text(t, style: small))]));
    final body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (context.largeText) Text(time, style: context.text.titleMedium!.copyWith(color: c.primary)),
      if (dateLine != null) Text(dateLine, style: context.text.labelMedium!.copyWith(color: c.primary)),
      Text(e.title(context.lang), style: context.text.titleMedium),
      if (e.placeName(context.lang).isNotEmpty) line(Icons.place_outlined, e.placeName(context.lang)),
      line(Icons.groups_outlined, e.club.name(context.lang)),
      const SizedBox(height: Space.sm),
      Wrap(spacing: Space.sm, runSpacing: Space.xs, children: [
        ?tag,
        if (live) StatusTag(l.liveNow, icon: Icons.sensors_rounded, tone: Tone.accent),
        if (e.points != null) StatusTag(l.pointsCount(e.points!), icon: Icons.star_outline_rounded),
        if (e.isFull && !e.hasEnded(ref.watch(clockProvider))) StatusTag(l.full, icon: Icons.event_busy_rounded, tone: Tone.warning),
        if (e.excusesAbsence) StatusTag(l.absenceExcused, icon: Icons.verified_outlined, tone: Tone.success),
      ]),
    ]);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap ?? () => context.push('/event/${e.id}'),
          borderRadius: Corner.medium,
          child: context.largeText
              ? Padding(padding: const EdgeInsets.symmetric(vertical: Space.md), child: body)
              : IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SizedBox(width: Sizes.timeRail, child: Padding(padding: const EdgeInsets.only(top: Space.md), child: _RailTime(d, e.startsAt))),
                    _Rail(live: live),
                    const SizedBox(width: Space.md),
                    Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: Space.md), child: body)),
                  ]),
                ),
        ),
      ),
    );
  }
}

class _RailTime extends StatelessWidget {
  const _RailTime(this.dates, this.at);
  final Dates dates;
  final DateTime at;
  @override
  Widget build(BuildContext context) {
    final parts = dates.time(at).split(' ');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(parts.first, style: context.text.titleLarge!.copyWith(color: context.colors.primary, height: 1)),
      Text(parts.last, style: context.text.labelSmall!.copyWith(color: context.colors.muted)),
    ]);
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.live});
  final bool live;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 14,
      child: Stack(alignment: Alignment.topCenter, children: [
        Positioned.fill(child: Center(child: Container(width: 2, color: c.line))),
        Container(
          margin: const EdgeInsets.only(top: Space.lg), width: live ? 14 : 10, height: live ? 14 : 10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: live ? c.accent : c.primary, border: Border.all(color: c.background, width: 2)),
        ),
      ]),
    );
  }
}
