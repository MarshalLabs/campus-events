import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/auth.dart';
import '../../auth/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/providers.dart';
import '../domain/admin.dart';
import 'providers.dart';

class ClubsAdminScreen extends ConsumerWidget {
  const ClubsAdminScreen({super.key});

  Future<void> _edit(BuildContext context, [Club? club]) => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _ClubSheet(club));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, p = ref.watch(profileProvider).value;
    final faculties = ref.watch(facultiesProvider).value ?? const <Faculty>[];
    return Scaffold(
      appBar: AppBar(title: Text(l.clubs)),
      body: AsyncView(
        value: ref.watch(clubsProvider), onRetry: () => ref.invalidate(clubsProvider),
        builder: (all) {
          final list = all.where((c) => p?.canManage(c.facultyId) ?? false).toList();
          return RefreshList(
            onRefresh: () => ref.refresh(clubsProvider.future),
            children: [
              if (list.isEmpty) EmptyState(icon: Icons.groups_outlined, title: l.noClubs),
              for (final c in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.md),
                  child: Panel(
                    padding: EdgeInsets.zero,
                    child: ExpansionTile(
                      shape: const Border(), title: Text(c.name(context.lang), style: context.text.titleMedium),
                      subtitle: Text([faculties.where((f) => f.id == c.facultyId).firstOrNull?.name(context.lang) ?? l.universityWide, if (!c.isActive) l.inactive].join(' · ')),
                      childrenPadding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
                      children: [
                        _Leaders(c),
                        Row(children: [
                          Expanded(child: OutlinedButton(onPressed: () => _edit(context, c), child: Text(l.editClub))),
                          const SizedBox(width: Space.sm),
                          Expanded(child: OutlinedButton(onPressed: () => context.push('/organizer/club/${c.id}'), child: Text(l.clubEvents))),
                        ]),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomAction(child: FilledButton.icon(onPressed: () => _edit(context), icon: const Icon(Icons.add_rounded), label: Text(l.addClub))),
    );
  }
}

class _Leaders extends ConsumerWidget {
  const _Leaders(this.club);
  final Club club;

  Future<void> _set(BuildContext context, WidgetRef ref, String role, String roleName) async {
    final l = context.l;
    final n = await askText(context, title: l.assignRole(roleName), label: l.studentNumber, action: l.assign, number: true, help: l.assignHelp);
    if (n == null) return;
    try {
      await ref.read(adminRepositoryProvider).setLeader(club.id, role, normalizeDigits(n));
      ref.invalidate(leadersProvider(club.id));
    } catch (e) {
      if (context.mounted) context.sayError(e);
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, String role, String name) async {
    final l = context.l;
    if (!await confirm(context, title: l.removeLeaderTitle(name), body: l.removeLeaderBody, yes: l.remove, danger: true)) return;
    try {
      await ref.read(adminRepositoryProvider).removeLeader(club.id, role);
      ref.invalidate(leadersProvider(club.id));
    } catch (e) {
      if (context.mounted) context.sayError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return AsyncView<List<Leader>>(
      value: ref.watch(leadersProvider(club.id)), onRetry: () => ref.invalidate(leadersProvider(club.id)),
      builder: (list) => Column(children: [
        for (final (role, label) in [('president', l.president), ('deputy', l.deputy)])
          Builder(builder: (context) {
            final who = list.where((x) => x.role == role).firstOrNull;
            return ListTile(
              contentPadding: EdgeInsets.zero, title: Text(who?.name ?? l.notAssigned), subtitle: Text(who == null ? label : '$label · ${ltr(who.studentNumber)}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(tooltip: l.assignRole(label), onPressed: () => _set(context, ref, role, label), icon: Icon(who == null ? Icons.person_add_alt_rounded : Icons.swap_horiz_rounded)),
                if (who != null) IconButton(tooltip: l.removeRole(label), onPressed: () => _remove(context, ref, role, who.name), icon: const Icon(Icons.person_remove_outlined)),
              ]),
            );
          }),
      ]),
    );
  }
}

class _ClubSheet extends ConsumerStatefulWidget {
  const _ClubSheet(this.club);
  final Club? club;
  @override
  ConsumerState<_ClubSheet> createState() => _ClubSheetState();
}

class _ClubSheetState extends ConsumerState<_ClubSheet> {
  final _key = GlobalKey<FormState>();
  late final _ar = TextEditingController(text: widget.club?.nameAr), _en = TextEditingController(text: widget.club?.nameEn);
  late String? _faculty = widget.club?.facultyId;
  late bool _active = widget.club?.isActive ?? true;
  @override
  void dispose() {
    _ar.dispose();
    _en.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, p = ref.watch(profileProvider).value!;
    final faculties = (ref.watch(facultiesProvider).value ?? const <Faculty>[]).where((f) => p.canManage(f.id)).toList();
    // Only the super admin moves a club to another faculty.
    final canChoose = p.isSuperAdmin || widget.club == null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _key,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.club == null ? l.addClub : l.editClub, style: context.text.titleLarge),
          FormText(controller: _ar, label: l.nameAr, max: 120),
          FormText(controller: _en, label: l.nameEn, max: 120),
          FormChoice<String>(label: l.faculty, required: !p.isSuperAdmin, value: _faculty, items: [for (final f in faculties) (f.id, f.name(context.lang))], onChanged: canChoose ? (v) => _faculty = v : null),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.activeClub), subtitle: Text(l.activeClubHelp), value: _active, onChanged: (v) => setState(() => _active = v)),
          const SizedBox(height: Space.lg),
          BusyButton(
            label: l.save,
            onPressed: () async {
              if (!_key.currentState!.validate()) return;
              await ref.read(adminRepositoryProvider).saveClub(id: widget.club?.id, nameAr: _ar.text.trim(), nameEn: _en.text.trim(), facultyId: _faculty, isActive: _active);
              ref.invalidate(clubsProvider);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ]),
      ),
    );
  }
}
