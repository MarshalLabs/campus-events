import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/providers.dart';
import '../../external_events/domain/external_event.dart';
import '../../external_events/presentation/external_card.dart';
import '../../external_events/presentation/providers.dart';
import '../domain/event.dart';
import 'event_card.dart';
import 'event_labels.dart';
import 'providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _text = TextEditingController();
  Timer? _typing;
  EventFilter _f = const EventFilter();

  @override
  void dispose() {
    _typing?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _query(String q) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), () => setState(() => _f = EventFilter(query: q.trim(), type: _f.type, clubId: _f.clubId, facultyId: _f.facultyId, from: _f.from, to: _f.to)));
  }

  Future<void> _filters() async {
    final r = await showModalBottomSheet<EventFilter>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _FilterSheet(_f));
    if (r != null) setState(() => _f = r);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, campus = ref.watch(searchProvider(_f));
    // Club, faculty and date belong to campus events, so outside results only follow the words.
    final outside = _f.count == 0 ? ref.watch(externalSearchProvider(ExternalFilter(query: _f.query))) : const AsyncData(<ExternalEvent>[]);
    return Scaffold(
      appBar: AppBar(
        title: TextField(controller: _text, autofocus: true, onChanged: _query, textInputAction: TextInputAction.search, decoration: InputDecoration(hintText: l.searchHint, isDense: true, prefixIcon: const Icon(Icons.search_rounded))),
        actions: [IconButton(tooltip: l.filters, onPressed: _filters, icon: Badge(isLabelVisible: _f.count > 0, label: Text('${_f.count}'), child: const Icon(Icons.tune_rounded)))],
      ),
      body: AsyncView(
        value: campus, onRetry: () => ref.invalidate(searchProvider),
        builder: (events) {
          final ext = outside.value ?? const [];
          if (events.isEmpty && ext.isEmpty && !outside.isLoading) {
            return EmptyState(icon: Icons.search_off_rounded, title: l.noResults, body: l.noResultsBody,
                action: _f.count == 0 ? null : OutlinedButton(onPressed: () => setState(() => _f = EventFilter(query: _f.query)), child: Text(l.clearFilters)));
          }
          return ListView(padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.huge), children: [
            if (events.isNotEmpty) SectionTitle(l.onCampus),
            for (final e in events) EventCard(e, showDate: true),
            if (ext.isNotEmpty) SectionTitle(l.outsideAsu),
            for (final e in ext) ExternalCard(e),
          ]);
        },
      ),
    );
  }
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet(this.start);
  final EventFilter start;
  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late EventType? _type = widget.start.type;
  late String? _club = widget.start.clubId, _faculty = widget.start.facultyId;
  late DateTime? _from = widget.start.from, _to = widget.start.to;

  Future<void> _pick() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(context: context, firstDate: DateTime(now.year, now.month, now.day), lastDate: now.add(const Duration(days: 365)));
    if (r == null) return;
    setState(() {
      _from = Dates.fromAmman(r.start.year, r.start.month, r.start.day);
      _to = Dates.fromAmman(r.end.year, r.end.month, r.end.day + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, d = context.dates;
    DropdownButtonFormField<String?> drop(String label, String? v, List<(String, String)> items, ValueChanged<String?> f) => DropdownButtonFormField(
        isExpanded: true, itemHeight: null, isDense: !context.largeText, selectedItemBuilder: (context) => chosenTexts(context, [l.all, for (final i in items) i.$2]), initialValue: v, decoration: InputDecoration(labelText: label), onChanged: f,
        items: [DropdownMenuItem(child: Text(l.all)), for (final i in items) DropdownMenuItem(value: i.$1, child: Padding(padding: const EdgeInsets.symmetric(vertical: Space.sm), child: Text(i.$2)))]);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.edge + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.filters, style: context.text.titleLarge),
        const SizedBox(height: Space.md),
        Wrap(spacing: Space.sm, children: [for (final t in EventType.values) ChoiceChip(label: Text(eventTypeLabel(l, t)), selected: _type == t, onSelected: (v) => setState(() => _type = v ? t : null))]),
        const SizedBox(height: Space.lg),
        drop(l.club, _club, [for (final c in ref.watch(clubsProvider).value ?? const <Club>[]) (c.id, c.name(context.lang))], (v) => _club = v),
        const SizedBox(height: Space.lg),
        drop(l.faculty, _faculty, [for (final f in ref.watch(facultiesProvider).value ?? const []) (f.id, f.name(context.lang))], (v) => _faculty = v),
        const SizedBox(height: Space.lg),
        OutlinedButton.icon(onPressed: _pick, icon: const Icon(Icons.date_range_rounded), label: Text(_from == null ? l.anyDate : '${d.date(_from!)} – ${d.date(_to!.subtract(const Duration(minutes: 1)))}')),
        const SizedBox(height: Space.lg),
        FilledButton(onPressed: () => Navigator.pop(context, EventFilter(query: widget.start.query, type: _type, clubId: _club, facultyId: _faculty, from: _from, to: _to)), child: Text(l.showResults)),
        TextButton(onPressed: () => Navigator.pop(context, EventFilter(query: widget.start.query)), child: Text(l.clearFilters)),
      ]),
    );
  }
}
