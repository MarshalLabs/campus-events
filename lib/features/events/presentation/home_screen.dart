import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/format/dates.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/account_button.dart';
import '../../auth/presentation/providers.dart';
import '../../external_events/domain/external_event.dart';
import '../../external_events/presentation/external_card.dart';
import '../../external_events/presentation/external_filters.dart';
import '../../external_events/presentation/providers.dart';
import '../../registration/domain/registration.dart';
import '../../registration/presentation/providers.dart';
import '../domain/event.dart';
import 'event_card.dart';
import 'providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _outside = false, _forYou = false;
  DateTime? _day;
  ExternalFilter _filter = const ExternalFilter();

  Future<void> _refresh() async {
    ref.invalidate(myEventsProvider);
    ref.invalidate(externalSearchProvider);
    ref.invalidate(upcomingEventsProvider);
    await ref.read(upcomingEventsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, now = ref.watch(clockProvider), name = ref.watch(profileProvider).value?.fullName ?? '';
    final events = ref.watch(upcomingEventsProvider), mine = ref.watch(myEventsProvider).value ?? const <MyEvent>[];
    final main = events.value == null ? null : homeCard(events.value!, mine, now);
    return Scaffold(
      body: Column(children: [
        TabHeader(
          leading: const AccountButton(), title: name.isEmpty ? l.tabHome : l.hello(name.split(' ').first), sub: context.dates.date(now),
          action: CircleAction(key: const Key('search'), icon: GateIcon.search, tooltip: l.search, onPressed: () => context.push('/search')),
        ),
        Expanded(
          child: RefreshList(
            onRefresh: _refresh, padding: const EdgeInsets.only(bottom: Space.xl),
            children: [
              if (main != null) _MainEvent(main),
              Padding(padding: EdgeInsets.only(top: main == null ? 0 : 14), child: WordTabs(labels: [l.onCampus, l.outsideAsu], selected: _outside ? 1 : 0, onChanged: (i) => setState(() => _outside = i == 1))),
              if (_outside) ..._outsideList() else AsyncView(value: events, onRetry: () => ref.invalidate(upcomingEventsProvider), builder: (all) => _campus(all, main?.event, now)),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _campus(List<Event> all, Event? shown, DateTime now) {
    final l = context.l, muted = context.text.bodyMedium!.copyWith(color: context.colors.muted), today = Dates.dayStart(now), day = _day ?? today;
    final interests = ref.watch(profileProvider).value?.interests ?? const [];
    final open = all.where((e) => e.status == EventStatus.published && !e.hasEnded(now)).toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    if (open.isEmpty) return EmptyState(icon: Icons.event_available_outlined, title: l.noEvents, body: l.noEventsBody);
    bool on(Event e, DateTime d) => isOnDay(e, d, today);
    final rest = open.where((e) => e.id != shown?.id).toList(), here = rest.where((e) => on(e, day)).toList();
    final after = rest.where((e) => !on(e, day) && e.startsAt.isAfter(day)).toList();
    final later = _forYou ? after.where((e) => interests.contains(e.type.name)).toList() : after;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Days(today: today, selected: day, count: (d) => open.where((e) => on(e, d)).length, onPick: (d) => setState(() => _day = d)),
      Padding(
        padding: Space.page,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (here.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: Space.sm), child: Text(l.nothingOnDay, style: muted)),
          for (final e in here) EventCard(e),
          if (after.isNotEmpty) SectionTitle(l.laterEvents, trailing: interests.isEmpty ? null : FilterChip(label: Text(l.forYou), selected: _forYou, onSelected: (v) => setState(() => _forYou = v))),
          for (final e in later) EventCard(e, showDate: true),
          if (after.isNotEmpty && later.isEmpty) ...[
            Text(l.noInterestMatch, style: muted),
            Align(alignment: AlignmentDirectional.centerStart, child: TextButton(onPressed: () => setState(() => _forYou = false), child: Text(l.showAllEvents))),
          ],
        ]),
      ),
    ]);
  }

  List<Widget> _outsideList() {
    final l = context.l, provider = externalSearchProvider(_filter);
    return [
      ExternalFilterBar(filter: _filter, onChanged: (f) => setState(() => _filter = f)),
      AsyncView(
        value: ref.watch(provider), onRetry: () => ref.invalidate(provider),
        builder: (list) => list.isEmpty
            ? EmptyState(icon: Icons.travel_explore_rounded, title: _filter.count > 0 ? l.noResults : l.noOutside, body: _filter.count > 0 ? l.noResultsBody : l.noOutsideBody)
            : Padding(padding: Space.page, child: Column(children: [for (final e in list) ExternalCard(e)])),
      ),
    ];
  }
}

/// The one event Home puts first, and why.
class HomeCard {
  const HomeCard(this.event, {required this.now, required this.live, required this.canCheckIn, required this.isMine});
  final Event event;
  final DateTime now;
  final bool live, canCheckIn, isMine;
}

/// First my event with check-in open, then my nearest event, then anything on now.
HomeCard? homeCard(List<Event> all, List<MyEvent> mine, DateTime now) {
  final own = [for (final m in mine) if (m.status == RegistrationStatus.registered && !m.attended && m.event.status == EventStatus.published && !m.event.hasEnded(now)) m.event]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  final attended = {for (final m in mine) if (m.attended) m.event.id};
  HomeCard card(Event e, {required bool isMine}) => HomeCard(e, now: now, live: e.isLive(now), canCheckIn: !attended.contains(e.id) && e.checkInIsOpen(now) && (isMine || e.allowsWalkIns), isMine: isMine);
  final e = own.where((e) => e.checkInIsOpen(now)).firstOrNull ?? own.firstOrNull;
  if (e != null) return card(e, isMine: true);
  final live = all.where((e) => e.isLive(now)).firstOrNull;
  return live == null ? null : card(live, isMine: false);
}

class _MainEvent extends StatelessWidget {
  const _MainEvent(this.card);
  final HomeCard card;
  @override
  Widget build(BuildContext context) {
    final l = context.l, d = context.dates, e = card.event, place = e.placeName(context.lang);
    final when = card.live ? l.untilTime(d.time(e.endsAt)) : '${d.near(e.startsAt, card.now)}${context.comma}${d.time(e.startsAt)}';
    void open() => context.push('/event/${e.id}');
    void directions() => context.push('/event/${e.id}/directions');
    return MainCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: open,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  height: 218,
                  child: Stack(fit: StackFit.expand, children: [
                    EventScene(e.type, cover: e.coverUrl, base: context.colors.card),
                    PositionedDirectional(top: Space.lg, start: Space.lg, end: Space.lg, child: Align(alignment: AlignmentDirectional.topStart, child: StatusTag(card.live ? l.happeningNow : l.nextUp, tone: card.live ? Tone.accent : Tone.plain))),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.edge, 6, Space.edge, 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.title(context.lang), style: context.text.headlineMedium!.copyWith(color: AppColors.onNight)),
                    const SizedBox(height: 2),
                    Text([if (place.isNotEmpty) place, when].join(context.comma), style: context.text.bodyMedium!.copyWith(color: AppColors.onNightMuted)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, 18),
          child: Flex(
            direction: context.largeText ? Axis.vertical : Axis.horizontal, mainAxisSize: MainAxisSize.min, crossAxisAlignment: context.largeText ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
            children: [
              _grow(context, card.canCheckIn
                  ? CardButton(key: const Key('home-check-in'), label: l.checkIn, icon: GateIcon.scan, onPressed: () => context.push('/scan'))
                  : e.point != null
                      ? CardButton(label: l.directions, icon: GateIcon.walk, onPressed: directions)
                      : CardButton(label: l.details, onPressed: open)),
              if (card.canCheckIn && e.point != null) ...[const SizedBox(width: 10, height: 10), CardButton(label: l.directions, icon: GateIcon.walk, strong: false, onPressed: directions)],
            ],
          ),
        ),
      ]),
    );
  }

  Widget _grow(BuildContext context, Widget w) => context.largeText ? w : Expanded(child: w);
}

/// Two weeks, six days at a time. The chosen day stands in an arch.
class _Days extends StatelessWidget {
  const _Days({required this.today, required this.selected, required this.count, required this.onPick});
  final DateTime today, selected;
  final int Function(DateTime) count;
  final ValueChanged<DateTime> onPick;
  @override
  Widget build(BuildContext context) {
    final l = context.l, d = context.dates, c = context.colors, scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final room = (MediaQuery.sizeOf(context).width - Space.lg * 2 - 6 * 5) / 6, width = scale > 1.15 ? room * scale * .85 : room;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, 10),
      child: Row(children: [
        for (var i = 0; i < 14; i++)
          Builder(builder: (context) {
            final day = today.add(Duration(days: i)), on = day == selected, n = count(day), radius = BorderRadius.vertical(top: Radius.circular(width / 2 < 26 ? width / 2 : 26), bottom: const Radius.circular(Corner.sm));
            final fg = on ? c.onPrimary : c.text;
            return Padding(
              padding: EdgeInsetsDirectional.only(end: i == 13 ? 0 : 6),
              child: Semantics(
                button: true, selected: on, inMutuallyExclusiveGroup: true, label: [if (i == 0) l.today, d.date(day), l.dayEvents(n)].join(context.comma), excludeSemantics: true, onTap: () => onPick(day),
                child: Material(
                  color: on ? c.primary : Colors.transparent, borderRadius: radius,
                  child: InkWell(
                    onTap: () => onPick(day), borderRadius: radius,
                    child: Container(
                      width: width, constraints: const BoxConstraints(minHeight: Sizes.touch), padding: const EdgeInsets.fromLTRB(0, 7, 0, 5),
                      child: Column(children: [
                        Text(i == 0 ? l.today : d.shortDay(day), maxLines: 1, style: context.text.bodySmall!.copyWith(fontSize: 13, height: 1.4, color: on ? fg : c.muted)),
                        Text('${Dates.amman(day).day}', style: context.text.titleLarge!.copyWith(fontSize: 20, color: n == 0 && !on ? c.muted : fg)),
                      ]),
                    ),
                  ),
                ),
              ),
            );
          }),
      ]),
    );
  }
}
