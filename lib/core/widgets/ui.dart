import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../art/icons.dart';
import '../config/brand.dart';
import '../error/failure.dart';
import '../error/failure_text.dart';
import '../format/dates.dart';
import '../providers.dart';
import '../theme/tokens.dart';

extension ContextX on BuildContext {
  L10n get l => L10n.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
  Dates get dates => Dates(lang);

  /// The list separator of the current language.
  String get comma => lang == 'ar' ? '، ' : ', ';
  bool get largeText => MediaQuery.textScalerOf(this).scale(16) > 22;

  void say(String message) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
  void sayError(Object error) => say(failureText(l, error));
}

/// Keeps emails, links and numbers left to right inside Arabic text.
/// A long email may break before the @, and not inside a word.
String ltr(String s) => '\u2066${s.replaceFirst('@', '\u200b@')}\u2069';

/// Light system icons over a dark picture or a full blue screen.
class OnDark extends StatelessWidget {
  const OnDark({super.key, required this.child, this.enabled = true});
  final bool enabled;
  final Widget child;
  @override
  Widget build(BuildContext context) => !enabled ? child : AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent), child: child);
}

/// An icon of the design ([GateIcon]) or a Material one.
Widget iconFor(Object icon, {double? size, Color? color}) => icon is GateIcon ? LineIcon(icon, size: size, color: color) : Icon(icon as IconData, size: size, color: color);

/// Text written by people. An Arabic message keeps its own direction inside the
/// English app, and the other way round, but starts at the same side as the rest.
class UserText extends StatelessWidget {
  const UserText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => Text(text, style: style, textAlign: Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.left,
      textDirection: Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr);
}

/// Loading, error and data for one provider, the same way on every screen.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.onRetry, required this.builder});
  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => switch (value) {
        AsyncValue(hasValue: true, :final value) => builder(value as T),
        AsyncValue(:final error?) => ErrorState(error: error, onRetry: onRetry),
        _ => const LoadingState(),
      };
}

/// Keeps each text inside its own item for TalkBack. Without it, plain texts join
/// around a heading and are read before it.
class Apart extends StatelessWidget {
  const Apart({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Semantics(container: true, explicitChildNodes: true, child: child);
}

/// Grey shapes in the place of a list, so the page does not jump when it arrives.
/// TalkBack says "Loading" only when it takes a moment. The shapes cannot be focused,
/// because the focus would be lost in the middle of the page when they go.
class LoadingState extends StatefulWidget {
  const LoadingState({super.key, this.rows = 4});
  final int rows;
  @override
  State<LoadingState> createState() => _LoadingStateState();
}

class _LoadingStateState extends State<LoadingState> {
  late final Timer _slow = Timer(const Duration(milliseconds: 600), () => SemanticsService.sendAnnouncement(View.of(context), context.l.loading, Directionality.of(context)));

  @override
  void initState() {
    super.initState();
    _slow;
  }

  @override
  void dispose() {
    _slow.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, double h) => FractionallySizedBox(widthFactor: w, child: Container(height: h, margin: const EdgeInsets.only(bottom: Space.sm), decoration: BoxDecoration(color: context.colors.soft, borderRadius: Corner.small)));
    return ExcludeSemantics(
        child: ListView(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.symmetric(horizontal: Space.edge, vertical: Space.md), children: [
          for (var i = 0; i < widget.rows; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.sm),
              child: Row(children: [
                Container(width: 56, height: 68, decoration: BoxDecoration(color: context.colors.soft, borderRadius: const BorderRadius.vertical(top: Radius.circular(28), bottom: Radius.circular(Corner.foot)))),
                const SizedBox(width: Corner.foot),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bar(.7, 18), bar(.9, 14), bar(.4, 12)])),
              ]),
            ),
        ]),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final offline = error is Failure && (error as Failure).kind == FailureKind.offline;
    return EmptyState(icon: offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded, title: offline ? context.l.offlineTitle : context.l.errorTitle,
        body: failureText(context.l, error), action: OutlinedButton(onPressed: onRetry, child: Text(context.l.retry)));
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.body, this.action});
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 40, color: context.colors.muted),
            const SizedBox(height: Space.md),
            Text(title, style: context.text.titleMedium, textAlign: TextAlign.center),
            if (body != null) Padding(padding: const EdgeInsets.only(top: Space.xs), child: Text(body!, style: context.text.bodyMedium!.copyWith(color: context.colors.muted), textAlign: TextAlign.center)),
            if (action != null) Padding(padding: const EdgeInsets.only(top: Space.lg), child: action),
          ]),
        ),
      );
}

/// [plain] is white, for a label on a picture. [accent] is only for "Happening now".
enum Tone { neutral, plain, success, warning, danger, accent }

/// One status in words on a solid label. Lists show at most one.
class StatusTag extends StatelessWidget {
  const StatusTag(this.label, {super.key, this.tone = Tone.neutral});
  final String label;
  final Tone tone;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      Tone.neutral => (c.neutralSoft, c.neutral), Tone.plain => (AppColors.onNight, AppColors.night), Tone.success => (c.successSoft, c.success), Tone.warning => (c.warningSoft, c.warning),
      Tone.danger => (c.dangerSoft, c.danger), Tone.accent => (c.accent, c.onAccent),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 28), padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Text(label, style: context.text.labelMedium!.copyWith(color: fg, height: 1.5)),
    );
  }
}

class InfoLine extends StatelessWidget {
  const InfoLine({super.key, required this.icon, required this.text, this.sub, this.onTap, this.tapIcon = Icons.chevron_right_rounded});
  final IconData icon, tapIcon;
  final String text;
  final String? sub;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: Corner.small,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: onTap == null ? 0 : Sizes.touch),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ExcludeSemantics(child: Icon(icon, size: Sizes.icon, color: context.colors.primary)),
              const SizedBox(width: Space.md),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(text, style: context.text.bodyLarge),
                if (sub != null) Text(sub!, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
              ])),
              if (onTap != null) Icon(tapIcon, color: context.colors.muted),
            ]),
          ),
        ),
      );
}

/// A tinted box for one thing the reader must know.
class Notice extends StatelessWidget {
  const Notice(this.text, {super.key, this.icon = Icons.info_outline_rounded, this.tone = Tone.neutral});
  final String text;
  final IconData icon;
  final Tone tone;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) { Tone.warning => (c.warningSoft, c.warning), Tone.danger => (c.dangerSoft, c.danger), Tone.success => (c.successSoft, c.success), _ => (c.soft, c.text) };
    return Container(
      width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Space.md),
      decoration: BoxDecoration(color: bg, borderRadius: Corner.medium),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ExcludeSemantics(child: Icon(icon, size: 20, color: fg)),
        const SizedBox(width: Space.sm),
        Expanded(child: Text(text, style: context.text.bodyMedium!.copyWith(color: fg))),
      ]),
    );
  }
}

/// A plain surface that groups things. No border, no shadow.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(Space.lg), this.color});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  @override
  Widget build(BuildContext context) => Material(color: color ?? context.colors.soft, borderRadius: BorderRadius.circular(Corner.footLarge), clipBehavior: Clip.antiAlias, child: Padding(padding: padding, child: child));
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Space.xl, bottom: Space.sm),
        child: Row(children: [Expanded(child: Semantics(header: true, headingLevel: 2, container: true, child: Text(text, style: context.text.titleLarge!.copyWith(fontSize: 20)))), ?trailing]),
      );
}

/// Runs an action once, shows progress, and explains any failure.
class BusyButton extends StatefulWidget {
  const BusyButton({super.key, required this.label, required this.onPressed, this.icon, this.outlined = false, this.danger = false, this.expand = true});
  final String label;
  final Future<void> Function()? onPressed;

  /// A [GateIcon] or an [IconData].
  final Object? icon;
  final bool outlined, danger, expand;
  @override
  State<BusyButton> createState() => _BusyButtonState();
}

class _BusyButtonState extends State<BusyButton> {
  bool _busy = false;
  Future<void> _run() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } catch (e) {
      if (mounted) context.sayError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final onPressed = widget.onPressed == null ? null : _run;
    final child = Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
      if (_busy)
        SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: widget.outlined ? c.primary : c.onPrimary, semanticsLabel: context.l.loading))
      else if (widget.icon != null)
        iconFor(widget.icon!, size: 22),
      if (_busy || widget.icon != null) const SizedBox(width: Space.sm),
      Flexible(child: Text(widget.label, textAlign: TextAlign.center)),
    ]);
    final button = widget.outlined
        ? OutlinedButton(onPressed: onPressed, style: widget.danger ? OutlinedButton.styleFrom(backgroundColor: c.soft, foregroundColor: c.danger) : null, child: child)
        : FilledButton(onPressed: onPressed, style: widget.danger ? FilledButton.styleFrom(backgroundColor: c.danger, foregroundColor: c.surface) : null, child: child);
    return widget.expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// The one main action, fixed at the bottom of the screen. Short facts about it
/// can sit beside it, as on event details.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.child, this.note, this.beside});
  final Widget child;
  final String? note;
  final Widget? beside;
  @override
  Widget build(BuildContext context) {
    final stack = beside != null && context.largeText;
    return Material(
      color: context.colors.background,
      child: SafeArea(
        top: false, minimum: const EdgeInsets.fromLTRB(Space.edge, 14, Space.edge, Space.edge),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (note != null) Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: Text(note!, style: context.text.bodySmall!.copyWith(color: context.colors.muted), textAlign: TextAlign.center)),
          if (beside == null) child else if (stack) ...[beside!, const SizedBox(height: Space.sm), child] else Row(children: [ConstrainedBox(constraints: const BoxConstraints(maxWidth: 150), child: beside), const SizedBox(width: Space.lg), Expanded(child: child)]),
        ]),
      ),
    );
  }
}

/// One line of a paper form: label, value, and a copy button.
class FormLine extends StatelessWidget {
  const FormLine({super.key, required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.colors.line))),
        child: Row(children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.sm),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
                Text(value, style: context.text.bodyLarge),
              ]),
            ),
          ),
          IconButton(tooltip: context.l.copyField(label), icon: const Icon(Icons.copy_rounded, size: 20), onPressed: () => copyText(context, value)),
        ]),
      );
}

void copyText(BuildContext context, String value) {
  Clipboard.setData(ClipboardData(text: value.replaceAll(RegExp('[\u2066\u2069]'), '')));
  context.say(context.l.copied);
}

Future<bool> confirm(BuildContext context, {required String title, String? body, required String yes, String? no, bool danger = false}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title), content: body == null ? null : Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(no ?? c.l.back)),
          FilledButton(style: danger ? FilledButton.styleFrom(backgroundColor: c.colors.danger, foregroundColor: c.colors.surface) : null, onPressed: () => Navigator.pop(c, true), child: Text(yes)),
        ],
      ),
    ) ?? false;

/// Asks for one line of text. Returns null when dismissed.
Future<String?> askText(BuildContext context, {required String title, required String label, required String action, String initial = '', bool number = false, String? help}) =>
    showDialog<String>(context: context, builder: (_) => _AskText(title: title, label: label, action: action, initial: initial, number: number, help: help));

class _AskText extends StatefulWidget {
  const _AskText({required this.title, required this.label, required this.action, required this.initial, required this.number, this.help});
  final String title, label, action, initial;
  final String? help;
  final bool number;
  @override
  State<_AskText> createState() => _AskTextState();
}

class _AskTextState extends State<_AskText> {
  late final _c = TextEditingController(text: widget.initial);
  String? _error;
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _done() => _c.text.trim().isEmpty ? setState(() => _error = context.l.requiredField) : Navigator.pop(context, _c.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title), scrollable: true,
        content: TextField(controller: _c, autofocus: true, keyboardType: widget.number ? TextInputType.number : TextInputType.multiline, minLines: 1, maxLines: widget.number ? 1 : 4,
            decoration: InputDecoration(labelText: widget.label, errorText: _error, helperText: widget.help)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l.back)), FilledButton(onPressed: _done, child: Text(widget.action))],
      );
}

/// The university's name. Its logo appears only when the official file is in the
/// project and the university has approved it.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.color});
  final Color? color;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (Brand.logoAsset case final logo? when Brand.approvedByUniversity) Padding(padding: const EdgeInsets.only(bottom: Space.md), child: Image.asset(logo, width: 64, height: 64, semanticLabel: context.l.universityLogo)),
        Text(context.lang == 'ar' ? Brand.universityAr : Brand.universityEn, style: context.text.titleSmall!.copyWith(color: color)),
      ]);
}

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(offlineProvider).value ?? false)) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity, color: context.colors.warningSoft, padding: const EdgeInsets.symmetric(horizontal: Space.edge, vertical: Space.sm),
        child: Row(children: [
          Icon(Icons.wifi_off_rounded, size: 18, color: context.colors.warning),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(context.l.offlineBanner, style: context.text.bodySmall!.copyWith(color: context.colors.warning))),
        ]),
      ),
    );
  }
}

/// Loading, error and empty states sit in the page; this pulls to refresh around a list.
class RefreshList extends StatelessWidget {
  const RefreshList({super.key, required this.onRefresh, required this.children, this.padding});
  final Future<void> Function() onRefresh;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  @override
  Widget build(BuildContext context) => PullToRefresh(
        onRefresh: onRefresh,
        child: ListView(padding: padding ?? const EdgeInsets.fromLTRB(Space.edge, 0, Space.edge, Space.huge), children: children),
      );
}

/// Pull down on the list inside to load again. A failure is said, not thrown.
class PullToRefresh extends StatelessWidget {
  const PullToRefresh({super.key, required this.onRefresh, required this.child});
  final Future<void> Function() onRefresh;
  final Widget child;
  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: () async {
          try {
            await onRefresh();
          } catch (e) {
            if (context.mounted) context.sayError(e);
          }
        },
        child: child,
      );
}
