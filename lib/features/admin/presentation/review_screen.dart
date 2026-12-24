import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/art/art.dart';
import '../../../core/art/icons.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/auth.dart' show normalizeDigits;
import '../../auth/presentation/providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_labels.dart';
import '../../events/presentation/providers.dart';
import '../../external_events/domain/external_event.dart';
import '../../external_events/presentation/external_screen.dart';
import '../../external_events/presentation/providers.dart';
import 'providers.dart';

/// Two buttons: approve, or reject with a reason.
class _Decision extends StatelessWidget {
  const _Decision({required this.approve, required this.onApprove, required this.onReject});
  final String approve;
  final Future<void> Function() onApprove;
  final Future<void> Function(String reason) onReject;
  @override
  Widget build(BuildContext context) => BottomAction(
        child: ButtonPair(
          secondFlex: 2,
          first: BusyButton(label: context.l.reject, outlined: true, danger: true, onPressed: () async {
            final reason = await showModalBottomSheet<String>(context: context, isScrollControlled: true, useSafeArea: true, useRootNavigator: true, builder: (_) => const _ReasonSheet());
            if (reason != null) await onReject(reason);
          }),
          second: BusyButton(key: const Key('approve'), label: approve, onPressed: onApprove),
        ),
      );
}

/// The usual reasons are one tap; the text stays editable.
class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet();
  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  final _text = TextEditingController();
  String? _error;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.edge + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, headingLevel: 1, container: true, child: Text(l.rejectTitle, style: context.text.headlineSmall)),
        Text(l.rejectHelp, style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
        const SizedBox(height: Space.lg),
        Text(l.commonReasons, style: context.text.titleSmall),
        const SizedBox(height: Space.sm),
        for (final r in [l.reasonPlace, l.reasonDate, l.reasonInfo])
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Material(
              color: _text.text == r ? context.colors.tint : context.colors.soft, borderRadius: Corner.medium, clipBehavior: Clip.antiAlias,
              child: Semantics(selected: _text.text == r, child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg), minTileHeight: Sizes.touch, title: Text(r), onTap: () => setState(() {
                _text.text = r;
                _error = null;
              }))),
            ),
          ),
        const SizedBox(height: Space.sm),
        TextField(key: const Key('reason'), controller: _text, minLines: 2, maxLines: 5, maxLength: 500, onChanged: (_) => setState(() => _error = null), decoration: InputDecoration(labelText: l.reason, errorText: _error, counterText: '')),
        const SizedBox(height: Space.lg),
        BusyButton(label: l.reject, danger: true, onPressed: () async => _text.text.trim().isEmpty ? setState(() => _error = l.requiredField) : Navigator.pop(context, _text.text.trim())),
      ]),
    );
  }
}

/// One request with its decision buttons, inside the Review tab or on its own page.
class RequestReview extends StatelessWidget {
  const RequestReview({super.key, required this.request, this.onDone});
  final Request request;
  final VoidCallback? onDone;
  @override
  Widget build(BuildContext context) => request.event != null ? EventReview(event: request.event!, onDone: onDone) : ExternalReview(id: request.id, onDone: onDone);
}

/// Opened from a notification.
class ReviewEventScreen extends ConsumerWidget {
  const ReviewEventScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(eventProvider(id)), header = PageHeader(title: context.l.review);
    if (e.value != null) return EventReview(event: e.value!, header: header, onDone: () => _leave(context));
    return PlainPage(title: context.l.review, body: AsyncView<Event>(value: e, onRetry: () => ref.invalidate(eventProvider(id)), builder: (_) => const LoadingState()));
  }
}

class ReviewExternalScreen extends StatelessWidget {
  const ReviewExternalScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context) => ExternalReview(id: id, header: PageHeader(title: context.l.review), onDone: () => _leave(context));
}

void _leave(BuildContext context) => context.canPop() ? context.pop() : context.go('/admin');

class EventReview extends ConsumerStatefulWidget {
  const EventReview({super.key, required this.event, this.header, this.onDone});
  final Event event;
  final Widget? header;
  final VoidCallback? onDone;
  @override
  ConsumerState<EventReview> createState() => _EventReviewState();
}

class _EventReviewState extends ConsumerState<EventReview> {

  /// One per admin: two people may share a phone.
  late final _lastPoints = 'last-points:${ref.read(profileProvider).value?.id}';
  Event get e => widget.event;

  /// Starts at what this admin gave last time. Never guessed the first time.
  late int? _points = e.points ?? ref.read(prefsProvider).getInt(_lastPoints);
  late bool _excused = e.excusesAbsence;
  bool _missing = false, _touched = false;
  final _pointsKey = GlobalKey();

  /// The admin approves this link, so all of it can be read and opened.
  Future<void> _openForm() async {
    final l = context.l, uri = Uri.parse(e.registrationUrl!);
    if (!await confirm(context, title: l.openSiteTitle, body: l.openSiteBody(ltr(uri.host)), yes: l.openSite)) return;
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) context.say(l.linkFailed);
  }

  void _done(String message) {
    ref.invalidate(waitingEventsProvider);
    ref.invalidate(eventProvider(e.id));
    ref.invalidate(upcomingEventsProvider);
    if (!mounted) return;
    context.say(message);
    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, d = context.dates, lang = context.lang, now = ref.watch(clockProvider), quiet = context.text.bodyMedium!.copyWith(color: context.colors.muted), pending = e.status == EventStatus.pending;
    final others = {for (final x in [...ref.watch(upcomingEventsProvider).value ?? const <Event>[], ...ref.watch(waitingEventsProvider).value ?? const <Event>[]]) x.id: x}.values;
    final other = lang == 'ar' ? (e.titleEn, TextDirection.ltr) : (e.titleAr, TextDirection.rtl), place = e.placeName(lang);
    return Scaffold(
      body: Column(children: [
        ?widget.header,
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(Space.edge, Space.sm, Space.edge, Space.xl), children: [
          Flex(
            direction: context.largeText ? Axis.vertical : Axis.horizontal, mainAxisSize: MainAxisSize.min, crossAxisAlignment: context.largeText ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              EventArt.of(e, width: 84, height: 104),
              const SizedBox(width: Space.lg, height: Space.md),
              Flexible(
                child: Apart(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Semantics(header: true, headingLevel: 1, container: true, child: Text(e.title(lang), style: context.text.headlineMedium!.copyWith(fontSize: 26))),
                  Text(other.$1, textDirection: other.$2, textAlign: lang == 'ar' ? TextAlign.right : TextAlign.left, style: quiet),
                  Text([e.club.name(lang), if (e.createdAt != null) l.createdAgo(now.difference(e.createdAt!).inDays.clamp(0, 999))].join(context.comma), style: quiet),
                ])),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!pending) Align(alignment: AlignmentDirectional.centerStart, child: statusTag(l, e.status)),
          if (e.status == EventStatus.rejected && e.rejectionReason != null) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Notice(l.rejectedBecause(e.rejectionReason!), tone: Tone.danger)),
          FactLine(l.type, eventTypeLabel(l, e.type)),
          if (e.faculty != null) FactLine(l.faculty, e.faculty!.name(lang)),
          FactLine(l.dateLabel, '${d.nearFull(e.startsAt, now)}${context.comma}${d.range(e.startsAt, e.endsAt)}'),
          FactLine(l.place, place.isEmpty ? l.notSetYet : place),
          if (e.usesGoogleForm) LinkRow(icon: Icons.link_rounded, label: l.formLink, sub: ltr(e.registrationUrl!), trailing: Icon(Icons.open_in_new_rounded, color: context.colors.muted), onTap: _openForm) else FactLine(l.seatsWord, e.capacity == null ? l.unlimited : '${e.capacity}'),
          for (final c in placeClashes(e, others)) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Notice(l.placeClash(c.title(lang), d.time(c.endsAt)), icon: Icons.warning_amber_rounded, tone: Tone.warning)),
          if (pending) ...[
            const SizedBox(height: Space.md),
            _Points(key: _pointsKey, value: _points, speak: _touched, onChanged: (v) => setState(() {
              _points = v;
              _missing = false;
              _touched = true;
            })),
            if (!_touched && e.points == null && _points != null) Text(l.pointsFromLast, style: quiet),
            if (_missing) Semantics(liveRegion: true, child: Text(l.setPointsFirst, style: context.text.bodyMedium!.copyWith(color: context.colors.danger))),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.absenceExcused, style: context.text.titleMedium), value: _excused, onChanged: (v) => setState(() => _excused = v)),
          ],
          if (e.allowsWalkIns) Text(l.walkInsAllowed, style: quiet),
          if (e.checkInRadius != null) Text('${l.checkDistance}: ${l.meters(e.checkInRadius!)}', style: quiet),
          for (final (title, text, dir) in [(l.descriptionAr, e.descriptionAr, TextDirection.rtl), (l.descriptionEn, e.descriptionEn, TextDirection.ltr)])
            if (text.isNotEmpty) ...[SectionTitle(title), Text(text, textDirection: dir, style: context.text.bodyLarge)],
        ])),
      ]),
      bottomNavigationBar: !pending ? null : _Decision(
          approve: l.approveAndPublish,
          onApprove: () async {
            final n = _points;
            if (n == null) {
              setState(() => _missing = true);
              return Scrollable.ensureVisible(_pointsKey.currentContext!, alignment: .5, duration: context.still ? Duration.zero : Motion.normal);
            }
            await ref.read(adminRepositoryProvider).approve(e.id, points: n, excusesAbsence: _excused);
            ref.read(prefsProvider).setInt(_lastPoints, n).ignore();
            _done(l.eventPublished);
          },
          onReject: (r) async {
            await ref.read(adminRepositoryProvider).reject(e.id, r);
            _done(l.eventRejected);
          },
        ),
    );
  }
}

/// Minus, the number, plus. Tapping the number types it.
class _Points extends StatelessWidget {
  const _Points({super.key, required this.value, required this.speak, required this.onChanged});
  final int? value;

  /// Read the number out when it changes, but not when the page opens.
  final bool speak;
  final ValueChanged<int> onChanged;

  Future<void> _type(BuildContext context) async {
    final l = context.l, typed = await askText(context, title: l.attendancePoints, label: l.points, action: l.save, initial: '${value ?? ''}', number: true, help: l.pointsHelp);
    if (typed == null || !context.mounted) return;
    final n = int.tryParse(normalizeDigits(typed));
    n == null || n < 0 || n > 100 ? context.say(l.pointsRange) : onChanged(n);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.colors, v = value;
    final controls = Row(mainAxisSize: MainAxisSize.min, children: [
      CircleAction(icon: GateIcon.minus, tooltip: l.fewer, background: c.tint, foreground: c.onTint, onPressed: v == null || v > 0 ? () => onChanged(v == null ? 0 : v - 1) : null),
      Semantics(
        button: true, liveRegion: speak, label: v == null ? l.pointsNotSet : l.pointsCount(v), hint: l.typePoints, excludeSemantics: true, onTap: () => _type(context),
        child: InkWell(
          key: const Key('points'), onTap: () => _type(context), borderRadius: Corner.small,
          child: ConstrainedBox(constraints: const BoxConstraints(minWidth: 60, minHeight: Sizes.touch), child: Center(widthFactor: 1, heightFactor: 1, child: Text(v == null ? '–' : '$v', style: context.text.headlineMedium!.copyWith(fontSize: 28)))),
        ),
      ),
      CircleAction(icon: GateIcon.plus, tooltip: l.more, background: c.tint, foreground: c.onTint, onPressed: v == null || v < 100 ? () => onChanged((v ?? 0) + 1) : null),
    ]);
    final label = Text(l.attendancePoints, style: context.text.titleMedium);
    return context.largeText ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [label, controls]) : Row(children: [Expanded(child: label), controls]);
  }
}

class ExternalReview extends ConsumerWidget {
  const ExternalReview({super.key, required this.id, this.header, this.onDone});
  final String id;
  final Widget? header;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, repo = ref.watch(externalRepositoryProvider), value = ref.watch(externalEventProvider(id));
    final reports = (ref.watch(openReportsProvider).value ?? const <ExternalReport>[]).where((r) => r.eventId == id).toList();
    void done(String message) {
      if (!context.mounted) return;
      ref.invalidate(waitingExternalProvider);
      ref.invalidate(openReportsProvider);
      ref.invalidate(externalSearchProvider);
      ref.invalidate(externalEventProvider(id));
      context.say(message);
      onDone?.call();
    }

    final e = value.value;
    return Scaffold(
      body: Column(children: [
        ?header,
        Expanded(child: AsyncView(
          value: value, onRetry: () => ref.invalidate(externalEventProvider(id)),
          builder: (e) => ListView(padding: const EdgeInsets.fromLTRB(Space.edge, Space.sm, Space.edge, Space.xl), children: [
            for (final r in reports) Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: Notice(l.reportedBecause(r.reason), icon: Icons.flag_outlined, tone: Tone.danger)),
            if (e.status == ExternalStatus.pending) Padding(padding: const EdgeInsets.only(bottom: Space.md), child: Notice(l.checkOrganizer, icon: Icons.fact_check_outlined, tone: Tone.warning)),
            Align(alignment: AlignmentDirectional.centerStart, child: EventArt(externalArt(e.type), width: 84, height: 104)),
            const SizedBox(height: Space.md),
            ExternalFacts(e),
            const SizedBox(height: Space.md),
            ButtonPair(
              secondFlex: 2,
              first: OutlinedButton(onPressed: () => context.push('/external-form?id=$id'), child: Text(l.edit)),
              second: OutlinedButton(onPressed: () => openOfficialSite(context, e), child: Text(l.openOfficialSite, textAlign: TextAlign.center)),
            ),
          ]),
        )),
      ]),
      bottomNavigationBar: switch (e?.status) {
        ExternalStatus.pending => _Decision(
            approve: l.approveAndPublish,
            onApprove: () async {
              if (!await confirm(context, title: l.approveOutsideTitle, body: l.checkOrganizer, yes: l.approveAndPublish)) return;
              await repo.review(id, approve: true);
              done(l.eventPublished);
            },
            onReject: (r) async {
              await repo.review(id, approve: false, reason: r);
              done(l.eventRejected);
            },
          ),
        ExternalStatus.published => BottomAction(
            child: Builder(builder: (context) {
              // Removing is never the loudest button.
              final remove = BusyButton(label: l.removeListing, danger: true, outlined: true, onPressed: () async {
                if (!await confirm(context, title: l.removeListingTitle, yes: l.removeListing, danger: true)) return;
                await repo.remove(id);
                done(l.listingRemoved);
              });
              return reports.isEmpty
                  ? remove
                  : ButtonPair(secondFlex: 2, first: remove, second: BusyButton(label: l.keepListing, onPressed: () async {
                      await repo.resolveReports(id);
                      done(l.reportClosed);
                    }));
            }),
          ),
        _ => null,
      },
    );
  }
}
