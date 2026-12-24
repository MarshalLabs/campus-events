import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/format/dates.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/providers.dart';
import '../../campus_map/presentation/providers.dart';
import '../../channels/presentation/providers.dart';
import '../../registration/domain/registration.dart';
import '../../registration/presentation/confirmation_sheet.dart';
import '../../registration/presentation/providers.dart';
import '../domain/event.dart';
import 'event_labels.dart';
import 'providers.dart';

class EventScreen extends ConsumerStatefulWidget {
  const EventScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends ConsumerState<EventScreen> with WidgetsBindingObserver {
  /// True while the student is away filling in a club's Google Form.
  bool _formOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _formOpen) {
      _formOpen = false;
      unawaited(_askIfFinished());
    }
  }

  Future<void> _askIfFinished() async {
    final l = context.l;
    if (!await confirm(context, title: l.formFinishedTitle, body: l.formFinishedBody, yes: l.yes, no: l.notYet) || !mounted) return;
    try {
      await _register(external: true);
    } catch (e) {
      if (mounted) context.sayError(e);
    }
  }

  Future<void> _register({bool external = false}) async {
    final e = ref.read(eventProvider(widget.id)).value!, box = ProviderScope.containerOf(context, listen: false);
    final result = await ref.read(registrationRepositoryProvider).register(e.id, external: external);
    refreshEventIn(box, e.id);
    if (mounted) await showConfirmation(context, e, result);
  }

  Future<void> _openForm(Event e) async {
    final l = context.l, uri = Uri.parse(e.registrationUrl!);
    if (!await confirm(context, title: l.googleFormTitle, body: l.googleFormBody(ltr(uri.host)), yes: l.openForm)) return;
    _formOpen = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!_formOpen && mounted) context.say(l.linkFailed);
  }

  Future<void> _cancel(Event e, bool waitlisted) async {
    final l = context.l;
    if (!await confirm(context, title: waitlisted ? l.leaveWaitlistTitle : l.cancelRegistrationTitle, body: waitlisted ? null : (e.usesGoogleForm ? l.cancelFormBody : l.cancelRegistrationBody), yes: waitlisted ? l.leaveWaitlist : l.cancelRegistration, danger: true)) return;
    if (!mounted) return;
    final box = ProviderScope.containerOf(context, listen: false);
    await ref.read(registrationRepositoryProvider).cancel(e.id);
    refreshEventIn(box, e.id);
    box.invalidate(unreadProvider);
    if (mounted) context.say(waitlisted ? l.leftWaitlist : l.registrationCancelled);
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(eventProvider(widget.id)), now = ref.watch(clockProvider);
    final mine = ref.watch(myEventsProvider).value?.where((m) => m.event.id == widget.id).firstOrNull;
    final e = value.value;
    final isStudent = ref.watch(profileProvider).value?.isStudent ?? true;
    return Scaffold(
      body: Column(children: [
        Expanded(child: OnDark(enabled: e != null, child: UnderButtons(
          page: SafeArea(top: e == null, bottom: false, child: Padding(padding: EdgeInsets.only(top: e == null ? 64 : 0), child: AsyncView(value: value, onRetry: () => ref.invalidate(eventProvider(widget.id)), builder: (e) => _Details(event: e, mine: mine, onCancel: () => _cancel(e, mine?.status == RegistrationStatus.waitlisted))))),
          buttons: const FloatingBack(),
        ))),
        const OfflineBanner(),
      ]),
      bottomNavigationBar: e == null || !isStudent || e.status == EventStatus.draft || e.status == EventStatus.pending || e.status == EventStatus.rejected ? null : _action(e, eventAction(e, registration: mine?.status, attended: mine?.attended ?? false, now: now)),
    );
  }

  Widget? _action(Event e, EventAction a) {
    // With large text these move into the page, so the button does not cover the event.
    final l = context.l, large = context.largeText, facts = large ? null : _PointsAndSeats(e);
    const key = Key('main-action');
    return switch (a) {
      EventAction.register => BottomAction(beside: facts, child: BusyButton(key: key, label: l.register, onPressed: _register)),
      EventAction.joinWaitlist => BottomAction(note: large ? null : l.waitlistNote, beside: facts, child: BusyButton(key: key, label: l.joinWaitlist, onPressed: _register)),
      EventAction.openForm => BottomAction(note: large ? null : l.googleFormNote, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          BusyButton(key: key, label: l.register, icon: Icons.open_in_new_rounded, onPressed: () => _openForm(e)),
          // Stays here, so "Not yet" or a closed app is never a dead end.
          TextButton(onPressed: _askIfFinished, child: Text(l.formSent)),
        ])),
      EventAction.getDirections => BottomAction(beside: facts, child: FilledButton(key: key, onPressed: () => context.push('/event/${e.id}/directions'), child: Text(l.directions))),
      EventAction.checkIn => BottomAction(beside: facts, child: BusyButton(key: key, label: l.checkIn, icon: GateIcon.scan, onPressed: () => context.push('/scan'))),
      EventAction.attended => BottomAction(child: OutlinedButton(key: key, onPressed: () => context.go('/my?show=attended'), child: Text(l.showMyEvents))),
      EventAction.waitlisted => BottomAction(child: Notice(l.onWaitlist, icon: Icons.hourglass_empty_rounded, tone: Tone.warning)),
      EventAction.ended => BottomAction(child: Notice(l.eventEnded, icon: Icons.event_busy_rounded)),
      EventAction.cancelled => BottomAction(child: Notice(l.eventCancelled, icon: Icons.cancel_outlined, tone: Tone.danger)),
    };
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.event, required this.mine, required this.onCancel});
  final Event event;
  final MyEvent? mine;
  final Future<void> Function() onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = event, l = context.l, now = ref.watch(clockProvider);
    final joined = mine?.status == RegistrationStatus.registered || (mine?.attended ?? false), waiting = mine?.status == RegistrationStatus.waitlisted;
    final unread = ref.watch(unreadProvider).value?[e.id] ?? 0, runs = ref.watch(profileProvider).value;
    final canRun = runs != null && (runs.leads(e.club.id) || runs.canManage(e.club.facultyId));
    final action = eventAction(e, registration: mine?.status, attended: mine?.attended ?? false, now: now);
    final hasButton = (runs?.isStudent ?? true) && e.status != EventStatus.draft && e.status != EventStatus.pending && e.status != EventStatus.rejected;
    // Points sit beside these buttons. Everywhere else they are in the page.
    final besideButton = hasButton && const {EventAction.register, EventAction.joinWaitlist, EventAction.getDirections, EventAction.checkIn}.contains(action);
    return EventPage(
      event: e, status: markTag(l, eventMark(e, registration: mine?.status, attended: mine?.attended ?? false, now: now)),
      onRefresh: () async {
        refreshEvent(ref, e.id);
        await ref.read(eventProvider(e.id).future);
      },
      showPoints: !besideButton,
      note: switch (action) { EventAction.joinWaitlist => l.waitlistNote, EventAction.openForm => l.googleFormNote, _ => null },
      // The main button already leads there.
      onDirections: e.point == null || action == EventAction.getDirections ? null : () => context.push('/event/${e.id}/directions'),
      links: [
        if (joined || canRun) LinkRow(icon: Icons.campaign_outlined, label: l.channel, sub: unread > 0 ? l.unreadCount(unread) : null, onTap: () => context.push('/event/${e.id}/channel')),
        if (e.excusesAbsence && mine?.status == RegistrationStatus.registered) LinkRow(icon: Icons.description_outlined, label: l.absenceDetails, onTap: () => context.push('/event/${e.id}/absence')),
        if (e.club.contact?.isNotEmpty ?? false) LinkRow(icon: Icons.mail_outline_rounded, label: l.contactClub, sub: ltr(e.club.contact!), trailing: Icon(Icons.copy_rounded, color: context.colors.muted), onTap: () => copyText(context, e.club.contact!)),
        if (canRun) LinkRow(icon: Icons.settings_outlined, label: l.manageEvent, onTap: () => context.push('/organizer/event/${e.id}')),
        if ((joined || waiting) && !(mine?.attended ?? false) && !e.hasEnded(now) && e.status == EventStatus.published)
          Padding(padding: const EdgeInsets.only(top: Space.md), child: BusyButton(label: waiting ? l.leaveWaitlist : l.cancelRegistration, outlined: true, danger: true, onPressed: onCancel)),
      ],
    );
  }
}

class _PointsAndSeats extends StatelessWidget {
  const _PointsAndSeats(this.e, {this.seats = true});
  final Event e;
  final bool seats;
  @override
  Widget build(BuildContext context) {
    final l = context.l, left = e.seatsLeft;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(e.points == null ? l.pointsNotSet : l.pointsCount(e.points!), style: context.text.titleLarge),
      if (seats && left != null) Text(l.seatsLeft(left), style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
    ]);
  }
}

/// What everyone sees about an event. The preview before sending uses the same page.
class EventPage extends ConsumerWidget {
  const EventPage({super.key, required this.event, this.status, this.onRefresh, this.onDirections, this.links = const [], this.preview = false, this.showPoints = false, this.note});
  final Event event;
  final Widget? status;

  /// What to know before pressing the main button. Shown here only with large text.
  final String? note;
  final bool preview, showPoints;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onDirections;
  final List<Widget> links;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider), e = event, l = context.l, d = context.dates, lang = context.lang, c = context.colors, quiet = context.text.bodyMedium!.copyWith(color: c.muted);
    Widget fact(String big, String small) => MergeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(big, style: context.text.titleLarge), Text(small, style: quiet)]));
    final place = e.booth?.name ?? e.place?.name(lang), near = e.booth != null ? e.place?.name(lang) : [e.place?.parent?.name(lang), if (e.place?.floor != null) l.floor(e.place!.floor!)].nonNulls.join(context.comma);
    // Today needs no date. Another day says its date under it, and an event over several days says when it ends.
    final today = Dates.sameDay(e.startsAt, now), lastDay = Dates.sameDay(e.startsAt, e.endsAt) ? '' : '${d.dayMonth(e.endsAt)}${context.comma}';
    final when = '${today ? l.today : d.weekday(e.startsAt)}${context.comma}${d.time(e.startsAt)}', ends = '${today ? '' : '${d.dayMonth(e.startsAt)}${context.comma}'}${today ? l.endsAtTime('$lastDay${d.time(e.endsAt)}') : l.untilTime('$lastDay${d.time(e.endsAt)}')}';
    final facts = [fact(when, ends), if (place != null) fact(place, near ?? '')];
    return SceneSheet(
      scene: EventScene(e.type, cover: e.coverUrl), height: preview ? 220 : 330, onRefresh: onRefresh,
      children: [
        if (status != null) Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: Align(alignment: AlignmentDirectional.centerStart, child: status)),
        Semantics(header: true, headingLevel: 1, container: true, child: Text(e.title(lang), style: context.text.displaySmall)),
        const SizedBox(height: Space.xs),
        Text([e.club.name(lang), ?e.faculty?.name(lang), eventTypeLabel(l, e.type)].join(context.comma), style: quiet),
        const SizedBox(height: 14),
        if (context.largeText) for (final f in facts) Padding(padding: const EdgeInsets.only(bottom: Space.md), child: f) else Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final (i, f) in facts.indexed) ...[if (i > 0) const SizedBox(width: Space.lg), Expanded(child: f)]]),
        if (showPoints || context.largeText) Padding(padding: EdgeInsets.only(top: context.largeText ? 0 : 14), child: _PointsAndSeats(e, seats: !e.hasEnded(now) && e.status != EventStatus.cancelled)),
        if (context.largeText) ...[if (note != null) Padding(padding: const EdgeInsets.only(top: Space.xs), child: Text(note!, style: quiet))],
        if (onDirections != null) Padding(padding: const EdgeInsets.only(top: 14), child: _WayThere(e, onDirections!)),
        if (e.description(lang).isNotEmpty) Padding(padding: const EdgeInsets.only(top: 14), child: UserText(e.description(lang), style: context.text.bodyLarge)),
        const SizedBox(height: Space.md),
        if (e.excusesAbsence) _Check(l.includesExcuse),
        if (e.allowsWalkIns) _Check(l.walkInsAllowed),
        if (e.usesGoogleForm) Padding(padding: const EdgeInsets.only(top: Space.xs), child: Text(l.seatsByClub, style: quiet)),
        ...links,
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [LineIcon(GateIcon.check, size: 22, color: context.colors.success), const SizedBox(width: Space.sm), Expanded(child: Text(text, style: context.text.bodyLarge!.copyWith(fontWeight: FontWeight.w500, color: context.colors.success)))]),
      );
}

/// Opens the pictures and steps to the place.
class _WayThere extends ConsumerWidget {
  const _WayThere(this.event, this.onTap);
  final Event event;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.colors, p = event.place;
    final hasSteps = p != null && !(ref.watch(routesProvider((p.id, p.parent?.id))).value?.isEmpty ?? true);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: c.tint, borderRadius: BorderRadius.circular(Corner.footLarge), clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 10),
              child: Row(children: [
                const PlaceArt(PlaceKind.path, height: 64), const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.howToGetThere, style: context.text.titleMedium),
                  Text(hasSteps ? l.stepsWithPictures : l.mapAndGoogle, style: context.text.bodySmall!.copyWith(color: c.tintMuted)),
                ])),
                LineIcon(GateIcon.forward, color: c.onTint),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
