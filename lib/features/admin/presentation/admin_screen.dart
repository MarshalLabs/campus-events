import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../events/presentation/event_card.dart';
import '../../events/presentation/event_labels.dart';
import '../../external_events/domain/external_event.dart';
import '../../external_events/presentation/external_card.dart';
import '../../external_events/presentation/providers.dart';
import 'providers.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final outside = ref.watch(waitingExternalProvider), reports = ref.watch(openReportsProvider);
    void reload() {
      ref.invalidate(waitingEventsProvider);
      ref.invalidate(waitingExternalProvider);
      ref.invalidate(openReportsProvider);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.approvals)),
      body: AsyncView(
        value: ref.watch(waitingEventsProvider), onRetry: reload,
        builder: (events) {
          final ext = outside.value ?? const <ExternalEvent>[], rep = reports.value ?? const <ExternalReport>[];
          return RefreshList(
            onRefresh: () async {
              reload();
              await ref.read(waitingEventsProvider.future);
            },
            children: [
              if (outside.hasError || reports.hasError) Notice(l.partFailed, tone: Tone.danger),
              if (events.isEmpty && ext.isEmpty && rep.isEmpty) Padding(padding: const EdgeInsets.only(top: Space.huge), child: EmptyState(icon: Icons.task_alt_rounded, title: l.nothingWaiting, body: l.nothingWaitingBody)),
              if (events.isNotEmpty) SectionTitle(l.clubEvents),
              for (final e in events) EventCard(e, showDate: true, tag: statusTag(l, e.status), onTap: () => context.push('/admin/event/${e.id}')),
              if (ext.isNotEmpty) SectionTitle(l.outsideSuggestions),
              for (final e in ext) ExternalCard(e, onTap: () => context.push('/admin/external/${e.id}')),
              if (rep.isNotEmpty) SectionTitle(l.reports),
              for (final r in rep) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Panel(padding: EdgeInsets.zero, child: ListTile(leading: const Icon(Icons.flag_outlined), title: Text(r.title), subtitle: Text(r.reason), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => context.push('/admin/external/${r.eventId}')))),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomAction(child: OutlinedButton.icon(onPressed: () => context.push('/external-form'), icon: const Icon(Icons.add_rounded), label: Text(l.addOutside))),
    );
  }
}
