import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/auth.dart';
import '../../auth/presentation/account_button.dart';
import '../../auth/presentation/providers.dart';
import '../domain/admin.dart';
import 'providers.dart';

/// Super admin only: faculties, their admins, and the staff who may sign in.
class PeopleAdminScreen extends ConsumerWidget {
  const PeopleAdminScreen({super.key});

  Future<void> _run(BuildContext context, WidgetRef ref, Future<void> Function(AdminRepository r) action) async {
    try {
      await action(ref.read(adminRepositoryProvider));
      ref.invalidate(facultyAdminsProvider);
      ref.invalidate(staffProvider);
      ref.invalidate(facultiesProvider);
    } catch (e) {
      if (context.mounted) context.sayError(e);
    }
  }

  Future<void> _addAdmin(BuildContext context, WidgetRef ref, Faculty f) async {
    final l = context.l;
    final login = await askText(context, title: l.addAdminFor(f.name(context.lang)), label: l.loginLabel, action: l.assign, help: l.addAdminHelp);
    if (login != null && context.mounted) await _run(context, ref, (r) => r.addAdmin(login, f));
  }

  Future<void> _addStaff(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final email = await askText(context, title: l.addStaff, label: l.staffEmail, action: l.add, help: l.addStaffHelp);
    if (email == null || !context.mounted) return;
    if (!looksLikeEmail(email)) return context.say(l.emailInvalid);
    await _run(context, ref, (r) => r.addStaff(email));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, admins = ref.watch(facultyAdminsProvider), staff = ref.watch(staffProvider);
    void sheet([Faculty? f]) => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, useRootNavigator: true, builder: (_) => _FacultySheet(f, onSave: (ar, en) => _run(context, ref, (r) => r.saveFaculty(id: f?.id, nameAr: ar, nameEn: en))));
    return Scaffold(
      body: Column(children: [
        TabHeader(leading: const AccountButton(), title: l.tabPeople),
        Expanded(child: AsyncView(
        value: ref.watch(facultiesProvider), onRetry: () => ref.invalidate(facultiesProvider),
        builder: (faculties) => RefreshList(
          onRefresh: () async {
            ref.invalidate(facultyAdminsProvider);
            ref.invalidate(staffProvider);
            ref.invalidate(facultiesProvider);
            await ref.read(facultiesProvider.future);
          },
          children: [
            if (admins.hasError || staff.hasError) Notice(l.partFailed, tone: Tone.danger),
            SectionTitle(l.faculties, trailing: TextButton.icon(onPressed: sheet, icon: const Icon(Icons.add_rounded), label: Text(l.add))),
            for (final f in faculties)
              ExpansionTile(
                shape: const Border(), tilePadding: EdgeInsets.zero, title: Text(f.name(context.lang)),
                subtitle: Text(l.adminCount((admins.value ?? const <FacultyAdmin>[]).where((a) => a.facultyId == f.id).length)),
                children: [
                  for (final a in (admins.value ?? const <FacultyAdmin>[]).where((a) => a.facultyId == f.id))
                    ListTile(title: Text(a.name ?? ltr(a.email)), subtitle: a.name == null ? null : Text(ltr(a.email)), trailing: IconButton(tooltip: l.removeAdmin, icon: const Icon(Icons.person_remove_outlined), onPressed: () async {
                      if (await confirm(context, title: l.removeLeaderTitle(a.name ?? ltr(a.email)), body: l.removeAdminBody, yes: l.remove, danger: true) && context.mounted) await _run(context, ref, (r) => r.removeAdmin(a.roleId));
                    })),
                  Wrap(children: [
                    TextButton(onPressed: () => _addAdmin(context, ref, f), child: Text(l.addAdmin)),
                    TextButton(onPressed: () => sheet(f), child: Text(l.edit)),
                    TextButton(style: TextButton.styleFrom(foregroundColor: context.colors.danger), onPressed: () async {
                      if (await confirm(context, title: l.deleteFacultyTitle, body: l.deleteFacultyBody, yes: l.delete, danger: true) && context.mounted) await _run(context, ref, (r) => r.deleteFaculty(f.id));
                    }, child: Text(l.delete)),
                  ]),
                ],
              ),
            SectionTitle(l.staffWhoCanSignIn, trailing: TextButton.icon(onPressed: () => _addStaff(context, ref), icon: const Icon(Icons.add_rounded), label: Text(l.add))),
            for (final s in staff.value ?? const <String>[])
              ListTile(contentPadding: EdgeInsets.zero, title: Text(ltr(s)), trailing: IconButton(tooltip: l.removeStaff, icon: const Icon(Icons.close_rounded), onPressed: () async {
                if (await confirm(context, title: l.removeLeaderTitle(ltr(s)), body: l.removeStaffBody, yes: l.remove, danger: true) && context.mounted) await _run(context, ref, (r) => r.removeStaff(s));
              })),
          ],
        ),
        )),
      ]),
    );
  }
}

class _FacultySheet extends StatefulWidget {
  const _FacultySheet(this.faculty, {required this.onSave});
  final Faculty? faculty;
  final Future<void> Function(String ar, String en) onSave;
  @override
  State<_FacultySheet> createState() => _FacultySheetState();
}

class _FacultySheetState extends State<_FacultySheet> {
  final _key = GlobalKey<FormState>();
  late final _ar = TextEditingController(text: widget.faculty?.nameAr), _en = TextEditingController(text: widget.faculty?.nameEn);
  @override
  void dispose() {
    _ar.dispose();
    _en.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.edge + MediaQuery.viewInsetsOf(context).bottom),
        child: Form(
          key: _key,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.faculty == null ? context.l.addFaculty : context.l.edit, style: context.text.titleLarge),
            FormText(controller: _ar, label: context.l.nameAr, max: 120),
            FormText(controller: _en, label: context.l.nameEn, max: 120),
            const SizedBox(height: Space.lg),
            BusyButton(label: context.l.save, onPressed: () async {
              if (!_key.currentState!.validate()) return;
              await widget.onSave(_ar.text.trim(), _en.text.trim());
              if (context.mounted) Navigator.pop(context);
            }),
          ]),
        ),
      );
}
