import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/auth.dart' show Faculty;
import '../../auth/presentation/account_button.dart';
import '../../auth/presentation/providers.dart';
import '../../external_events/presentation/providers.dart';
import 'providers.dart';
import 'review_screen.dart';

/// The requests that wait, one at a time and the most urgent first. After a
/// decision the next one takes its place. A wide screen shows the list beside it.
class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});
  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  int _i = 0;
  bool _list = false;
  String? _faculty;

  Future<void> _reload() async {
    ref.invalidate(waitingExternalProvider);
    ref.invalidate(openReportsProvider);
    ref.invalidate(waitingEventsProvider);
    await ref.read(waitingEventsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, p = ref.watch(profileProvider).value, faculties = ref.watch(facultiesProvider).value ?? const <Faculty>[], value = ref.watch(requestsProvider);
    final mine = p == null || p.isSuperAdmin ? null : faculties.where((f) => p.adminFacultyIds.contains(f.id)).firstOrNull;
    final wide = MediaQuery.sizeOf(context).width >= 840, asList = _list && !wide;
    final all = value.value ?? const <Request>[], list = _faculty == null ? all : all.where((r) => r.event?.faculty?.id == _faculty).toList();
    final failed = ref.watch(waitingExternalProvider).hasError || ref.watch(openReportsProvider).hasError;
    final i = list.isEmpty ? 0 : _i.clamp(0, list.length - 1);
    // After a decision the next request takes the same place. Say so, before anyone
    // presses Approve again without knowing that the page changed.
    ref.listen(requestsProvider, (old, now) {
      final before = old?.value ?? const <Request>[], after = now.value ?? const <Request>[];
      if (_list || after.isEmpty || after.length >= before.length) return;
      final next = after[_i.clamp(0, after.length - 1)], title = next.event?.title(context.lang) ?? next.external?.title(context.lang);
      if (title != null) SemanticsService.sendAnnouncement(View.of(context), l.nextRequestIs(title), Directionality.of(context));
    });

    return Scaffold(
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TabHeader(
          leading: const AccountButton(), title: mine?.name(context.lang) ?? l.workspaceAdmin, sub: value.hasValue ? l.waitingDecisions(all.length) : null,
        ),
        if ((p?.isSuperAdmin ?? false) && all.isNotEmpty) _FacultyChips(faculties: faculties, value: _faculty, onChanged: (f) => setState(() {
          _faculty = f;
          _i = 0;
        })),
        if (failed) Padding(padding: Space.page, child: Notice(l.partFailed, tone: Tone.danger)),
        Expanded(
          child: AsyncView(
            value: value, onRetry: _reload,
            builder: (_) {
              if (list.isEmpty) return RefreshList(onRefresh: _reload, children: [Padding(padding: const EdgeInsets.only(top: Space.huge), child: EmptyState(icon: Icons.task_alt_rounded, title: l.nothingWaiting, body: l.nothingWaitingBody))]);
              final rows = RefreshList(onRefresh: _reload, children: [
                for (final (k, r) in list.indexed)
                  _RequestRow(r, selected: wide && k == i, onTap: () => setState(() {
                    _i = k;
                    _list = false;
                  })),
              ]);
              if (asList) return rows;
              final r = list[i];
              final one = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (list.length > 1) _Segments(count: list.length, at: i, onList: wide ? null : () => setState(() => _list = true)),
                Expanded(child: RequestReview(key: ValueKey(r.id), request: r)),
              ]);
              // Its own messages, so that they float above the decision buttons and not over them.
              return ScaffoldMessenger(child: wide ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SizedBox(width: 380, child: rows), Expanded(child: one)]) : one);
            },
          ),
        ),
      ]),
    );
  }
}

class _FacultyChips extends StatelessWidget {
  const _FacultyChips({required this.faculties, required this.value, required this.onChanged});
  final List<Faculty> faculties;
  final String? value;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.md),
        child: Row(children: [
          for (final f in [null, ...faculties])
            Padding(padding: const EdgeInsetsDirectional.only(end: Space.sm), child: ChoiceChip(label: Text(f?.name(context.lang) ?? context.l.allFaculties), selected: value == f?.id, onSelected: (_) => onChanged(f?.id))),
        ]),
      );
}

/// Which request this is, and the list to choose another one from.
class _Segments extends StatelessWidget {
  const _Segments({required this.count, required this.at, this.onList});
  final int count, at;
  final VoidCallback? onList;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(Space.edge, 0, Space.sm, Space.sm),
        child: Row(children: [
          Expanded(
            child: Semantics(
              label: context.l.requestOf(at + 1, count), image: true,
              child: Row(children: [
                for (var k = 0; k < count.clamp(1, 12); k++)
                  Expanded(child: Container(height: 6, margin: EdgeInsetsDirectional.only(end: k == count.clamp(1, 12) - 1 ? 0 : 6), decoration: BoxDecoration(color: k == at.clamp(0, 11) ? context.colors.primary : context.colors.line, borderRadius: BorderRadius.circular(3)))),
              ]),
            ),
          ),
          onList == null ? const SizedBox(width: Space.md, height: Sizes.touch) : IconButton(key: const Key('request-list'), tooltip: context.l.requestList, onPressed: onList, icon: const Icon(Icons.format_list_bulleted_rounded)),
        ]),
      );
}

class _RequestRow extends StatelessWidget {
  const _RequestRow(this.r, {required this.selected, required this.onTap});
  final Request r;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l = context.l, d = context.dates, lang = context.lang, e = r.event, x = r.external;
    final row = e != null
        ? PictureRow(padding: const EdgeInsets.symmetric(vertical: Space.sm, horizontal: Space.sm), picture: EventArt.of(e), title: e.title(lang), line: '${d.date(e.startsAt)}${context.comma}${d.time(e.startsAt)}', quiet: e.club.name(lang), onTap: onTap)
        : x != null
            ? PictureRow(padding: const EdgeInsets.symmetric(vertical: Space.sm, horizontal: Space.sm), picture: EventArt(externalArt(x.type)), title: x.title(lang), line: d.date(x.startsAt), quiet: l.outsideSuggestion, onTap: onTap)
            : PictureRow(padding: const EdgeInsets.symmetric(vertical: Space.sm, horizontal: Space.sm), picture: LetterArch(r.report!.title, size: 56), title: r.report!.title, line: r.report!.reason, quiet: l.reportedListing, onTap: onTap);
    return Semantics(selected: selected, child: Material(color: selected ? context.colors.tint : Colors.transparent, borderRadius: Corner.medium, clipBehavior: Clip.antiAlias, child: row));
  }
}
