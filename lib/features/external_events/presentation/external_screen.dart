import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/art/art.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/providers.dart';
import '../domain/external_event.dart';
import 'external_labels.dart';
import 'providers.dart';

/// Shows the site address, then opens the browser.
Future<void> openOfficialSite(BuildContext context, ExternalEvent e) async {
  final l = context.l;
  if (!await confirm(context, title: l.openSiteTitle, body: l.openSiteBody(ltr(e.host)), yes: l.openSite)) return;
  if (!await launchUrl(Uri.parse(e.officialUrl), mode: LaunchMode.externalApplication) && context.mounted) context.say(l.linkFailed);
}

class ExternalScreen extends ConsumerWidget {
  const ExternalScreen({super.key, required this.id});
  final String id;

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final reason = await askText(context, title: l.reportTitle, label: l.reportReason, action: l.sendReport, help: l.reportHelp);
    if (reason == null) return;
    try {
      await ref.read(externalRepositoryProvider).report(id, reason);
      if (context.mounted) context.say(l.reportSent);
    } catch (e) {
      if (context.mounted) context.sayError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, value = ref.watch(externalEventProvider(id)), e = value.value;
    final saved = (ref.watch(savedExternalProvider).value ?? const []).any((x) => x.id == id);
    final student = ref.watch(profileProvider).value?.isStudent ?? false;
    final closed = e?.registrationClosed(ref.watch(clockProvider)) ?? false;
    final save = e == null || !student
        ? null
        : CircleAction(
            tooltip: saved ? l.unsave : l.save, icon: saved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded, background: context.colors.background,
            onPressed: () async {
              try {
                await ref.read(externalRepositoryProvider).setSaved(id, !saved);
                ref.invalidate(savedExternalProvider);
                if (context.mounted) context.say(saved ? l.removedFromSaved : (closed ? l.savedToMyEvents : l.savedWithReminder));
              } catch (e) {
                if (context.mounted) context.sayError(e);
              }
            },
          );
    return Scaffold(
      body: OnDark(
        enabled: e != null,
        child: UnderButtons(
          page: SafeArea(
            top: e == null, bottom: false,
            child: Padding(
              padding: EdgeInsets.only(top: e == null ? 64 : 0),
              child: AsyncView(
                value: value, onRetry: () => ref.invalidate(externalEventProvider(id)),
                builder: (e) => SceneSheet(scene: EventScene(externalArt(e.type)), height: 280, children: [
                  ExternalFacts(e),
                  if (student) Padding(padding: const EdgeInsets.only(top: Space.lg), child: TextButton.icon(onPressed: () => _report(context, ref), icon: const Icon(Icons.flag_outlined), label: Text(l.reportListing))),
                ]),
              ),
            ),
          ),
          buttons: Row(children: [const Expanded(child: FloatingBack()), if (save != null) SafeArea(child: Padding(padding: const EdgeInsets.all(Space.lg), child: save))]),
        ),
      ),
      bottomNavigationBar: e == null
          ? null
          : BottomAction(
              note: closed ? null : l.registerOnSite,
              child: closed ? Notice(l.registrationClosed, icon: Icons.lock_clock_outlined, tone: Tone.danger) : BusyButton(label: l.openOfficialSite, icon: Icons.open_in_new_rounded, onPressed: () => openOfficialSite(context, e))),
    );
  }
}

/// Outside places have no pin of ours, so the maps app searches for the address.
Future<void> _openPlace(BuildContext context, ExternalEvent e) async {
  final uri = Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': [e.place, e.city].nonNulls.join(', ')});
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
  if (!ok && context.mounted) context.say(context.l.linkFailed);
}

/// All facts about an outside event. The admin's review screen shows the same.
class ExternalFacts extends ConsumerWidget {
  const ExternalFacts(this.e, {super.key});
  final ExternalEvent e;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, d = context.dates, lang = context.lang, now = ref.watch(clockProvider);
    final closed = e.registrationClosed(now);
    return Apart(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(header: true, headingLevel: 1, container: true, child: Text(e.title(lang), style: context.text.displaySmall)),
      const SizedBox(height: Space.xs),
      Text([l.outsideAsu, externalTypeLabel(l, e.type), fieldLabel(l, e.field)].join(context.comma), style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
      const SizedBox(height: Space.md),
      Notice(l.outsideNote),
      const SizedBox(height: Space.sm),
      InfoLine(icon: Icons.business_rounded, text: e.organizer, sub: l.organizer),
      InfoLine(icon: Icons.schedule_rounded, text: d.fullDate(e.startsAt), sub: d.range(e.startsAt, e.endsAt)),
      InfoLine(icon: Icons.timer_outlined, text: '${d.fullDate(e.deadline)}${context.comma}${d.time(e.deadline)}', sub: closed ? l.registrationClosed : '${l.deadline}${context.comma}${l.daysLeft(e.daysLeft(now))}'),
      InfoLine(icon: e.isOnline ? Icons.videocam_outlined : Icons.place_outlined, text: e.isOnline ? l.online : [e.place, e.city].nonNulls.join(context.comma),
          sub: e.isOnline ? null : l.showOnMap, tapIcon: Icons.open_in_new_rounded, onTap: e.isOnline ? null : () => _openPlace(context, e)),
      InfoLine(icon: Icons.payments_outlined, text: feeLabel(l, e.fee), sub: l.fee),
      if (e.eligibility != null) InfoLine(icon: Icons.people_outline_rounded, text: e.eligibility!, sub: l.whoCanJoin),
      if (e.teamSize != null) InfoLine(icon: Icons.group_add_outlined, text: e.teamSize!, sub: l.teamSize),
      InfoLine(icon: Icons.link_rounded, text: ltr(e.host), sub: l.officialSite),
      if (e.description(lang).isNotEmpty) ...[SectionTitle(l.aboutEvent), UserText(e.description(lang), style: context.text.bodyLarge)],
    ]));
  }
}
