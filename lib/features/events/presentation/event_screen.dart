import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/providers.dart';
import '../../campus_map/domain/place.dart';
import '../../campus_map/presentation/directions.dart';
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
    final e = ref.read(eventProvider(widget.id)).value!;
    final result = await ref.read(registrationRepositoryProvider).register(e.id, external: external);
    refreshEvent(ref, e.id);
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
    await ref.read(registrationRepositoryProvider).cancel(e.id);
    refreshEvent(ref, e.id);
    ref.invalidate(unreadProvider);
    if (mounted) context.say(waitlisted ? l.leftWaitlist : l.registrationCancelled);
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(eventProvider(widget.id)), now = ref.watch(clockProvider);
    final mine = ref.watch(myEventsProvider).value?.where((m) => m.event.id == widget.id).firstOrNull;
    final e = value.value;
    final isStudent = ref.watch(profileProvider).value?.isStudent ?? true;
    return Scaffold(
      appBar: AppBar(),
      body: Column(children: [
        Expanded(child: AsyncView(value: value, onRetry: () => ref.invalidate(eventProvider(widget.id)), builder: (e) => _Details(event: e, mine: mine, onCancel: () => _cancel(e, mine?.status == RegistrationStatus.waitlisted)))),
        const OfflineBanner(),
      ]),
      bottomNavigationBar: e == null || !isStudent || e.status == EventStatus.draft || e.status == EventStatus.pending || e.status == EventStatus.rejected ? null : _action(e, eventAction(e, registration: mine?.status, attended: mine?.attended ?? false, now: now)),
    );
  }

  Widget? _action(Event e, EventAction a) {
    final l = context.l;
    return switch (a) {
      EventAction.register => BottomAction(note: e.seatsLeft == null ? null : l.seatsLeft(e.seatsLeft!), child: BusyButton(key: const Key('main-action'), label: l.register, onPressed: _register)),
      EventAction.joinWaitlist => BottomAction(note: l.waitlistNote, child: BusyButton(key: const Key('main-action'), label: l.joinWaitlist, onPressed: _register)),
      EventAction.openForm => BottomAction(note: l.googleFormNote, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          BusyButton(key: const Key('main-action'), label: l.register, icon: Icons.open_in_new_rounded, onPressed: () => _openForm(e)),
          // Stays here, so "Not yet" or a closed app is never a dead end.
          TextButton(onPressed: _askIfFinished, child: Text(l.formSent)),
        ])),
      EventAction.getDirections => BottomAction(child: BusyButton(key: const Key('main-action'), label: l.getDirections, icon: Icons.directions_walk_rounded, onPressed: () => openDirections(context, ref, e.point))),
      EventAction.checkIn => BottomAction(child: BusyButton(key: const Key('main-action'), label: l.checkIn, icon: Icons.qr_code_scanner_rounded, onPressed: () => context.push('/scan'))),
      EventAction.attended => BottomAction(child: OutlinedButton.icon(key: const Key('main-action'), onPressed: () => context.push('/activities'), icon: const Icon(Icons.check_circle_rounded), label: Text(l.attendedAction))),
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
    final e = event, l = context.l, d = context.dates, lang = context.lang, now = ref.watch(clockProvider);
    final joined = mine?.status == RegistrationStatus.registered || (mine?.attended ?? false);
    final waiting = mine?.status == RegistrationStatus.waitlisted;
    final unread = ref.watch(unreadProvider).value?[e.id] ?? 0;
    final runs = ref.watch(profileProvider).value;
    final canRun = runs != null && (runs.leads(e.club.id) || runs.canManage(e.club.facultyId));
    return RefreshList(
      onRefresh: () async {
        refreshEvent(ref, e.id);
        await ref.read(eventProvider(e.id).future);
      },
      children: [
        if (e.coverUrl != null) ClipRRect(borderRadius: Corner.medium, child: CachedNetworkImage(imageUrl: e.coverUrl!, height: 160, fit: BoxFit.cover, errorWidget: (_, _, _) => const SizedBox.shrink())),
        Wrap(spacing: Space.sm, runSpacing: Space.xs, children: [
          StatusTag(eventTypeLabel(l, e.type), icon: Icons.label_outline_rounded),
          if (e.isLive(now)) StatusTag(l.liveNow, icon: Icons.sensors_rounded, tone: Tone.accent),
          if (joined) StatusTag(l.registered, icon: Icons.check_circle_outline_rounded, tone: Tone.success),
          if (e.excusesAbsence) StatusTag(l.absenceExcused, icon: Icons.verified_outlined, tone: Tone.success),
        ]),
        const SizedBox(height: Space.sm),
        Semantics(header: true, child: Text(e.title(lang), style: context.text.headlineSmall)),
        const SizedBox(height: Space.md),
        InfoLine(icon: Icons.schedule_rounded, text: d.fullDate(e.startsAt), sub: d.range(e.startsAt, e.endsAt)),
        if (e.point != null) InfoLine(icon: Icons.place_outlined, text: e.placeName(lang), sub: l.showOnMap, onTap: () => context.push('/event/${e.id}/map')),
        InfoLine(icon: Icons.groups_outlined, text: e.club.name(lang), sub: e.faculty?.name(lang)),
        InfoLine(icon: Icons.star_outline_rounded, text: e.points == null ? l.pointsNotSet : l.pointsCount(e.points!), sub: l.pointsRecordedNote),
        InfoLine(icon: Icons.event_seat_outlined, text: e.usesGoogleForm ? l.seatsByClub : (e.seatsLeft == null ? l.noSeatLimit : l.seatsLeft(e.seatsLeft!)), sub: e.allowsWalkIns ? l.walkInsAllowed : null),
        if (e.club.contact?.isNotEmpty ?? false) InfoLine(icon: Icons.mail_outline_rounded, text: ltr(e.club.contact!), sub: l.contactClub, tapIcon: Icons.copy_rounded, onTap: () => copyText(context, e.club.contact!)),
        if (joined || canRun)
          Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: Panel(padding: EdgeInsets.zero, child: Column(children: [
              ListTile(leading: const Icon(Icons.campaign_outlined), title: Text(l.channel), subtitle: unread > 0 ? Text(l.unreadCount(unread)) : null, trailing: const Icon(Icons.chevron_right_rounded), onTap: () => context.push('/event/${e.id}/channel')),
              if (e.excusesAbsence && mine?.status == RegistrationStatus.registered)
                ListTile(leading: const Icon(Icons.description_outlined), title: Text(l.absenceDetails), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => context.push('/event/${e.id}/absence')),
              if (canRun) ListTile(leading: const Icon(Icons.settings_outlined), title: Text(l.manageEvent), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => context.push('/organizer/event/${e.id}')),
            ])),
          ),
        if (e.description(lang).isNotEmpty) ...[SectionTitle(l.aboutEvent), UserText(e.description(lang), style: context.text.bodyLarge)],
        if (e.place != null) HallSteps(place: e.place!),
        if ((joined || waiting) && !(mine?.attended ?? false) && !e.hasEnded(now) && e.status == EventStatus.published)
          Padding(padding: const EdgeInsets.only(top: Space.xl), child: BusyButton(label: waiting ? l.leaveWaitlist : l.cancelRegistration, outlined: true, danger: true, onPressed: onCancel)),
      ],
    );
  }
}

/// Written steps from the entrance to the hall. GPS is not exact enough indoors.
class HallSteps extends StatelessWidget {
  const HallSteps({super.key, required this.place});
  final Place place;
  @override
  Widget build(BuildContext context) {
    final l = context.l, steps = place.steps(context.lang);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(l.howToFind),
      if (place.parent != null) Text([place.parent!.name(context.lang), if (place.floor != null) l.floor(place.floor!)].join(context.comma), style: context.text.titleSmall),
      if (steps.isEmpty) Text(l.noSteps, style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
      for (final (i, s) in steps.indexed)
        Padding(
          padding: const EdgeInsets.only(top: Space.sm),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${i + 1}', style: context.text.titleMedium!.copyWith(color: context.colors.primary)),
            const SizedBox(width: Space.md),
            Expanded(child: Text(s, style: context.text.bodyLarge)),
          ]),
        ),
      if (place.photoUrl != null) Padding(padding: const EdgeInsets.only(top: Space.md), child: ClipRRect(borderRadius: Corner.medium, child: CachedNetworkImage(imageUrl: place.photoUrl!, errorWidget: (_, _, _) => const SizedBox.shrink(), imageBuilder: (_, p) => Image(image: p, semanticLabel: l.photoOf(place.name(context.lang)))))),
      if (!place.isVerified) Padding(padding: const EdgeInsets.only(top: Space.md), child: Notice(l.placeUnverified, icon: Icons.report_gmailerrorred_rounded, tone: Tone.warning)),
    ]);
  }
}
