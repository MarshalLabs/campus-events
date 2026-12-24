import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/files.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ui.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_card.dart';
import '../../events/presentation/event_labels.dart';
import '../../events/presentation/providers.dart';
import 'providers.dart';

class ClubScreen extends ConsumerWidget {
  const ClubScreen({super.key, required this.clubId});
  final String clubId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, now = ref.watch(clockProvider);
    final club = (ref.watch(clubsProvider).value ?? const <Club>[]).where((c) => c.id == clubId).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(club?.name(context.lang) ?? l.club), actions: [
        if (club != null) IconButton(tooltip: l.editClub, onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _ClubSheet(club)), icon: const Icon(Icons.edit_outlined)),
      ]),
      body: AsyncView(
        value: ref.watch(clubEventsProvider(clubId)), onRetry: () => ref.invalidate(clubEventsProvider(clubId)),
        builder: (list) {
          bool past(Event e) => e.status == EventStatus.cancelled || e.hasEnded(now);
          Widget card(Event e) => EventCard(e, showDate: true, tag: statusTag(l, e.status), onTap: () => context.push('/organizer/event/${e.id}'));
          final open = list.where((e) => !past(e)).toList(), done = list.where(past).toList();
          return RefreshList(
            onRefresh: () => ref.refresh(clubEventsProvider(clubId).future),
            children: [
              OutlinedButton.icon(onPressed: () => context.push('/external-form?club=$clubId'), icon: const Icon(Icons.public_rounded), label: Text(l.suggestOutside)),
              if (list.isEmpty) Padding(padding: const EdgeInsets.only(top: Space.xl), child: EmptyState(icon: Icons.event_outlined, title: l.noClubEvents, body: l.noClubEventsBody)),
              if (open.isNotEmpty) SectionTitle(l.upcoming),
              ...open.map(card),
              if (done.isNotEmpty) SectionTitle(l.past),
              ...done.reversed.map(card),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomAction(child: FilledButton.icon(onPressed: () => context.push('/organizer/new?club=$clubId'), icon: const Icon(Icons.add_rounded), label: Text(l.createEvent))),
    );
  }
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
    final f = await ref.read(filePickerProvider)();
    if (f == null || !mounted) return;
    if (!f.isImage) return context.say(context.l.imageTypes);
    if (f.size > 2 * 1024 * 1024) return context.say(context.l.logoTooBig);
    final url = await ref.read(organizerRepositoryProvider).uploadLogo(widget.club.id, await f.read(), f.mime!);
    if (mounted) setState(() => _logo = url);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.editClub, style: context.text.titleLarge),
        const SizedBox(height: Space.md),
        Row(children: [
          Container(width: 64, height: 64, clipBehavior: Clip.antiAlias, decoration: BoxDecoration(color: context.colors.soft, borderRadius: Corner.medium),
              child: _logo == null ? const Icon(Icons.groups_outlined) : CachedNetworkImage(imageUrl: _logo!, errorWidget: (_, _, _) => const Icon(Icons.groups_outlined))),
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
