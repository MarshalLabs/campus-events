import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/account_button.dart';
import '../../channels/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_card.dart';
import '../../external_events/domain/external_event.dart';
import '../../external_events/presentation/external_card.dart';
import '../../external_events/presentation/providers.dart';
import '../../points/domain/points.dart';
import '../../points/presentation/providers.dart';
import '../domain/registration.dart';
import 'providers.dart';

class MyEventsScreen extends ConsumerStatefulWidget {
  const MyEventsScreen({super.key, this.attended = false});
  final bool attended;
  @override
  ConsumerState<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends ConsumerState<MyEventsScreen> {
  late bool _attended = widget.attended;

  Future<void> _refresh() async {
    ref.invalidate(savedExternalProvider);
    ref.invalidate(unreadProvider);
    ref.invalidate(activitiesProvider);
    ref.invalidate(myEventsProvider);
    await ref.read(myEventsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, now = ref.watch(clockProvider), saved = ref.watch(savedExternalProvider).value ?? const <ExternalEvent>[];
    bool past(MyEvent m) => m.event.hasEnded(now) || m.event.status == EventStatus.cancelled;
    return Scaffold(
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TabHeader(leading: const AccountButton(), title: l.tabMyEvents),
        WordTabs(labels: [l.upcoming, l.attendedTab], selected: _attended ? 1 : 0, onChanged: (i) => setState(() => _attended = i == 1)),
        const SizedBox(height: Space.sm),
        Expanded(
          child: AsyncView(
            value: ref.watch(myEventsProvider), onRetry: () => ref.invalidate(myEventsProvider),
            builder: (all) => _attended
                ? AsyncView(
                    value: ref.watch(activitiesProvider), onRetry: () => ref.invalidate(activitiesProvider),
                    builder: (done) => _done(done, all.where((m) => past(m) && !m.attended).toList(), saved.where((e) => e.hasEnded(now)).toList()),
                  )
                : _coming(all.where((m) => !past(m) && !(m.attended && m.event.hasEnded(now))).toList(), saved.where((e) => !e.hasEnded(now)).toList()),
          ),
        ),
      ]),
    );
  }

  Widget _coming(List<MyEvent> list, List<ExternalEvent> outside) {
    final l = context.l, unread = ref.watch(unreadProvider).value ?? const {};
    list.sort((a, b) => a.event.startsAt.compareTo(b.event.startsAt));
    return RefreshList(onRefresh: _refresh, children: [
      if (list.isEmpty && outside.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: Space.huge),
          child: EmptyState(icon: Icons.event_note_outlined, title: l.noUpcoming, body: l.noUpcomingBody, action: FilledButton(onPressed: () => context.go('/home'), child: Text(l.browseEvents))),
        ),
      for (final m in list) EventCard(m.event, showDate: true, quiet: (unread[m.event.id] ?? 0) > 0 ? l.unreadCount(unread[m.event.id]!) : null),
      if (outside.isNotEmpty) SectionTitle(l.savedOutside),
      for (final e in outside) ExternalCard(e),
    ]);
  }

  Widget _done(List<Activity> done, List<MyEvent> missed, List<ExternalEvent> outside) {
    final l = context.l, c = context.colors, total = totalPoints(done);
    final left = done.where((a) => a.submission == SubmissionStatus.notSubmitted && !a.isReversed).toList();
    missed.sort((a, b) => b.event.startsAt.compareTo(a.event.startsAt));
    return RefreshList(onRefresh: _refresh, children: [
      if (done.isEmpty)
        Padding(padding: const EdgeInsets.only(top: Space.xl), child: EmptyState(icon: Icons.assignment_outlined, title: l.noActivities, body: l.noActivitiesBody))
      else ...[
        Panel(
          color: c.tint, padding: const EdgeInsets.all(Space.edge),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            MergeSemantics(
              child: Wrap(spacing: Space.md, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text('$total', key: const Key('points'), style: context.text.displayLarge!.copyWith(color: c.onTint, height: 1)),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.pointsWord(total), style: context.text.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                  Text(l.recordedFrom(done.length), style: context.text.bodyMedium!.copyWith(color: c.tintMuted)),
                ]),
              ]),
            ),
            if (left.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: Space.lg),
                child: Panel(
                  color: c.background, padding: const EdgeInsetsDirectional.fromSTEB(Space.lg, 14, 14, 14),
                  child: Flex(
                    direction: context.largeText ? Axis.vertical : Axis.horizontal, mainAxisSize: MainAxisSize.min, crossAxisAlignment: context.largeText ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        flex: context.largeText ? 0 : 1, fit: context.largeText ? FlexFit.loose : FlexFit.tight,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l.formsLeft(left.length), style: context.text.titleMedium), Text(l.formsReady, style: context.text.bodySmall!.copyWith(color: c.muted))]),
                      ),
                      const SizedBox(width: Space.md, height: Space.sm),
                      FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(88, Sizes.touch)), onPressed: () => context.push('/activity/${left.last.attendanceId}'), child: Text(l.begin)),
                    ],
                  ),
                ),
              ),
          ]),
        ),
        Padding(padding: const EdgeInsets.only(top: Space.sm), child: Text(l.recordedInAppNote, style: context.text.bodySmall!.copyWith(color: c.muted))),
        SectionTitle(l.eventsAttended),
        LayoutBuilder(builder: (context, box) {
          final columns = context.largeText ? 2 : (box.maxWidth ~/ 116).clamp(3, 6), width = (box.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(spacing: 12, runSpacing: 18, children: [for (final a in done) SizedBox(width: width, child: _Attended(a))]);
        }),
      ],
      if (missed.isNotEmpty) SectionTitle(l.notAttended),
      for (final m in missed) EventCard(m.event, showDate: true),
      if (outside.isNotEmpty) SectionTitle(l.savedOutside),
      for (final e in outside) ExternalCard(e),
    ]);
  }
}

/// An attended event, as an arch in the collection.
class _Attended extends StatelessWidget {
  const _Attended(this.a);
  final Activity a;
  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.colors, done = a.submission != SubmissionStatus.notSubmitted;
    final (state, color) = a.isReversed ? (l.pointsReversed, c.danger) : done ? (l.handedIn, c.success) : (l.notHandedIn, c.warning);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          key: Key('activity-${a.attendanceId}'), borderRadius: Corner.medium, onTap: () => context.push('/activity/${a.attendanceId}'),
          child: Column(children: [
            EventArt.of(a.event, width: 88, height: 102),
            const SizedBox(height: Space.sm),
            Text(a.event.title(context.lang), style: context.text.titleSmall, textAlign: TextAlign.center),
            Text(state, style: context.text.bodySmall!.copyWith(color: color, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }
}
