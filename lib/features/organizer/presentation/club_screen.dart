import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/files.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/account_button.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/providers.dart';
import '../../workspace/workspace.dart';
import 'providers.dart';

/// The club as students see it, and what leaders can change.
class ClubScreen extends ConsumerWidget {
  const ClubScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.colors, id = ref.watch(workspaceProvider).clubId;
    return Scaffold(
      body: Column(children: [
        TabHeader(leading: const AccountButton(), title: l.tabClub),
        Expanded(
          child: AsyncView(
            value: ref.watch(clubsProvider), onRetry: () => ref.invalidate(clubsProvider),
            builder: (all) {
              final club = all.where((c) => c.id == id).firstOrNull;
              if (club == null) return EmptyState(icon: Icons.groups_outlined, title: l.notAvailable);
              return ListView(padding: const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.huge), children: [
                Row(children: [
                  LetterArch.square(club.name(context.lang), size: 88, image: club.logoUrl),
                  const SizedBox(width: Space.lg),
                  Expanded(child: Semantics(header: true, headingLevel: 1, container: true, child: Text(club.name(context.lang), style: context.text.headlineMedium))),
                ]),
                SectionTitle(l.aboutClub),
                (club.description ?? '').isEmpty ? Text(l.noAbout, style: context.text.bodyLarge!.copyWith(color: c.muted)) : UserText(club.description!, style: context.text.bodyLarge),
                if ((club.contact ?? '').isNotEmpty) LinkRow(icon: Icons.mail_outline_rounded, label: ltr(club.contact!), sub: l.contact, trailing: Icon(Icons.copy_rounded, color: c.muted), onTap: () => copyText(context, club.contact!)),
                const SizedBox(height: Space.lg),
                OutlinedButton(onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, useRootNavigator: true, builder: (_) => _ClubSheet(club)), child: Text(l.editClub)),
                const SizedBox(height: Space.lg),
                LinkRow(icon: Icons.public_rounded, label: l.suggestOutside, sub: l.suggestOutsideHelp, onTap: () => context.push('/external-form?club=$id')),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

/// Uploads a new logo and returns its address, or null when nothing was chosen.
Future<String?> pickClubLogo(BuildContext context, WidgetRef ref, String clubId) async {
  final repo = ref.read(organizerRepositoryProvider), f = await ref.read(filePickerProvider)();
  if (f == null || !context.mounted) return null;
  if (!f.isImage || f.size > 2 * 1024 * 1024) {
    context.say(f.isImage ? context.l.logoTooBig : context.l.imageTypes);
    return null;
  }
  return repo.uploadImage(clubId, await f.read(), f.mime!);
}

class _ClubSheet extends ConsumerStatefulWidget {
  const _ClubSheet(this.club);
  final Club club;
  @override
  ConsumerState<_ClubSheet> createState() => _ClubSheetState();
}

class _ClubSheetState extends ConsumerState<_ClubSheet> {
  late final _about = TextEditingController(text: widget.club.description), _contact = TextEditingController(text: widget.club.contact);
  late String? _logo = widget.club.logoUrl;
  @override
  void dispose() {
    _about.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final url = await pickClubLogo(context, ref, widget.club.id);
    if (url != null && mounted) setState(() => _logo = url);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.edge + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, headingLevel: 1, container: true, child: Text(l.editClub, style: context.text.titleLarge)),
        const SizedBox(height: Space.md),
        Row(children: [
          LetterArch.square(widget.club.name(context.lang), size: 64, image: _logo),
          const SizedBox(width: Space.md),
          Expanded(child: BusyButton(label: l.changeLogo, outlined: true, onPressed: _pickLogo)),
        ]),
        FormText(controller: _about, label: l.aboutClub, required: false, lines: 3, max: 1000),
        FormText(controller: _contact, label: l.contact, help: l.contactHelp, required: false, max: 200),
        const SizedBox(height: Space.lg),
        BusyButton(
          label: l.save,
          onPressed: () async {
            await ref.read(organizerRepositoryProvider).saveClub(widget.club.id, description: _about.text.trim(), contact: _contact.text.trim(), logoUrl: _logo);
            ref.invalidate(clubsProvider);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ]),
    );
  }
}
