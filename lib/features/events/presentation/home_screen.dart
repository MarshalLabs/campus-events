import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/providers.dart';
import '../../external_events/domain/external_event.dart';
import '../../external_events/presentation/external_card.dart';
import '../../external_events/presentation/external_filters.dart';
import '../../external_events/presentation/providers.dart';
import '../../notifications/presentation/providers.dart';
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
  ExternalFilter _filter = const ExternalFilter();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          _Header(outside: _outside, onSwitch: (v) => setState(() => _outside = v)),
          Expanded(child: _outside ? _outsideList() : _campusList()),
        ]),
      );

  Widget _campusList() {
    final l = context.l, now = ref.watch(clockProvider);
    final interests = ref.watch(profileProvider).value?.interests ?? const [];
    return AsyncView(
      value: ref.watch(upcomingEventsProvider), onRetry: () => ref.invalidate(upcomingEventsProvider),
      builder: (all) {
        final g = groupForHome(_forYou ? all.where((e) => interests.contains(e.type.name)).toList() : all, now, Dates.dayStart(now));
        List<Widget> section(String title, List<Event> list, String empty, {bool date = false}) => [
              SectionTitle(title),
              if (list.isEmpty) Text(empty, style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
              for (final e in list) EventCard(e, showDate: date),
            ];
        return RefreshList(
          onRefresh: () => ref.refresh(upcomingEventsProvider.future),
          children: [
            if (interests.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: Space.md), child: Align(alignment: AlignmentDirectional.centerStart, child: FilterChip(label: Text(l.forYou), selected: _forYou, onSelected: (v) => setState(() => _forYou = v)))),
            if (g.isEmpty)
              Padding(padding: const EdgeInsets.only(top: Space.huge), child: _forYou && all.isNotEmpty
                  ? EmptyState(icon: Icons.event_available_outlined, title: l.noInterestMatch, action: OutlinedButton(onPressed: () => setState(() => _forYou = false), child: Text(l.showAllEvents)))
                  : EmptyState(icon: Icons.event_available_outlined, title: l.noEvents, body: l.noEventsBody))
            else ...[
              ...section(l.happeningNow, g.now, l.nothingNow),
              ...section(l.today, g.today, l.nothingToday),
              ...section(l.thisWeek, g.week, l.nothingThisWeek, date: true),
              if (g.later.isNotEmpty) ...section(l.later, g.later, '', date: true),
            ],
          ],
        );
      },
    );
  }

  Widget _outsideList() {
    final l = context.l, provider = externalSearchProvider(_filter);
    return Column(children: [
      ExternalFilterBar(filter: _filter, onChanged: (f) => setState(() => _filter = f)),
      Expanded(
        child: AsyncView(
          value: ref.watch(provider), onRetry: () => ref.invalidate(provider),
          builder: (list) => RefreshList(
            onRefresh: () => ref.refresh(provider.future),
            children: list.isEmpty
                ? [Padding(padding: const EdgeInsets.only(top: Space.huge), child: EmptyState(icon: Icons.travel_explore_rounded, title: _filter.count > 0 ? l.noResults : l.noOutside, body: _filter.count > 0 ? l.noResultsBody : l.noOutsideBody))]
                : [for (final e in list) ExternalCard(e)],
          ),
        ),
      ),
    ]);
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.outside, required this.onSwitch});
  final bool outside;
  final ValueChanged<bool> onSwitch;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.colors, unread = ref.watch(unreadInboxProvider);
    return OnHeader(child: Material(
      color: c.header,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Semantics(header: true, child: Text(context.dates.date(ref.watch(clockProvider)), style: context.text.headlineSmall!.copyWith(color: c.onHeader)))),
              IconButton(color: c.onHeader, tooltip: l.scanCode, onPressed: () => context.push('/scan'), icon: const Icon(Icons.qr_code_scanner_rounded)),
              IconButton(
                color: c.onHeader, tooltip: unread > 0 ? '${l.inbox}${context.comma}${l.unreadCount(unread)}' : l.inbox, onPressed: () => context.push('/inbox'),
                icon: Badge(isLabelVisible: unread > 0, backgroundColor: c.accent, textColor: c.onAccent, label: ExcludeSemantics(child: Text('$unread')), child: const Icon(Icons.notifications_outlined)),
              ),
            ]),
            const SizedBox(height: Space.md),
            Semantics(
              button: true,
              child: InkWell(
                key: const Key('search'), onTap: () => context.push('/search'), borderRadius: Corner.medium,
                child: Ink(
                  padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.md), decoration: BoxDecoration(color: c.surface, borderRadius: Corner.medium, border: Border.all(color: c.muted)),
                  child: Row(children: [Icon(Icons.search_rounded, color: c.muted), const SizedBox(width: Space.sm), Expanded(child: Text(l.searchHint, style: context.text.bodyLarge!.copyWith(color: c.muted)))]),
                ),
              ),
            ),
            const SizedBox(height: Space.md),
            Row(children: [for (final o in const [false, true]) Expanded(child: _Tab(label: o ? l.outsideAsu : l.onCampus, selected: outside == o, onTap: () => onSwitch(o)))]),
          ]),
        ),
      ),
    ));
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected, button: true, inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: Sizes.touch), alignment: Alignment.center, padding: const EdgeInsets.all(Space.sm),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: selected ? c.accent : c.header, width: 3))),
          child: Text(label, textAlign: TextAlign.center, style: context.text.labelLarge!.copyWith(color: selected ? c.onHeader : c.onHeaderMuted)),
        ),
      ),
    );
  }
}
