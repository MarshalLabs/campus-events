import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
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
String ltr(String s) => '\u2066$s\u2069';

/// The dark header colour behind the system status bar, with light system icons on it.
class OnHeader extends StatelessWidget {
  const OnHeader({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent), child: child);
}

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

class LoadingState extends StatelessWidget {
  const LoadingState({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
        label: context.l.loading,
        liveRegion: true,
        child: ExcludeSemantics(
          child: ListView(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.all(Space.lg),
            children: [
              for (final w in const [0.4, 1.0, 1.0, 1.0])
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart, widthFactor: w,
                  child: Container(height: w < 1 ? 20 : 88, margin: const EdgeInsets.only(bottom: Space.md),
                      decoration: BoxDecoration(color: context.colors.soft, borderRadius: Corner.medium)),
                ),
            ],
          ),
        ),
      );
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

enum Tone { neutral, success, warning, danger, accent }

/// Status with an icon and words, so it never depends on colour alone.
class StatusTag extends StatelessWidget {
  const StatusTag(this.label, {super.key, required this.icon, this.tone = Tone.neutral});
  final String label;
  final IconData icon;
  final Tone tone;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      Tone.neutral => (c.soft, c.text),
      Tone.success => (c.successSoft, c.success),
      Tone.warning => (c.warningSoft, c.warning),
      Tone.danger => (c.dangerSoft, c.danger),
      Tone.accent => (c.accent, c.onAccent),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
      decoration: BoxDecoration(color: bg, borderRadius: Corner.small),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        ExcludeSemantics(child: Icon(icon, size: 15, color: fg)),
        const SizedBox(width: Space.xs),
        Flexible(child: Text(label, style: context.text.labelMedium!.copyWith(color: fg))),
      ]),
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
      width: double.infinity, padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(color: bg, borderRadius: Corner.medium),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ExcludeSemantics(child: Icon(icon, size: 20, color: fg)),
        const SizedBox(width: Space.sm),
        Expanded(child: Text(text, style: context.text.bodyMedium!.copyWith(color: fg))),
      ]),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(Space.lg)});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Material(
        color: context.colors.surface,
        shape: RoundedRectangleBorder(borderRadius: Corner.medium, side: BorderSide(color: context.colors.line)),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Space.xl, bottom: Space.sm),
        child: Row(children: [Expanded(child: Semantics(header: true, child: Text(text, style: context.text.titleMedium))), ?trailing]),
      );
}

/// Runs an action once, shows progress, and explains any failure.
class BusyButton extends StatefulWidget {
  const BusyButton({super.key, required this.label, required this.onPressed, this.icon, this.outlined = false, this.danger = false, this.expand = true});
  final String label;
  final Future<void> Function()? onPressed;
  final IconData? icon;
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
        Icon(widget.icon, size: 20),
      if (_busy || widget.icon != null) const SizedBox(width: Space.sm),
      Flexible(child: Text(widget.label, textAlign: TextAlign.center)),
    ]);
    final button = widget.outlined
        ? OutlinedButton(onPressed: onPressed, style: widget.danger ? OutlinedButton.styleFrom(foregroundColor: c.danger, side: BorderSide(color: c.danger)) : null, child: child)
        : FilledButton(onPressed: onPressed, style: widget.danger ? FilledButton.styleFrom(backgroundColor: c.danger, foregroundColor: c.surface) : null, child: child);
    return widget.expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// The one main action, fixed at the bottom of the screen.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.child, this.note});
  final Widget child;
  final String? note;
  @override
  Widget build(BuildContext context) => Material(
        color: context.colors.surface,
        shape: Border(top: BorderSide(color: context.colors.line)),
        child: SafeArea(
          top: false, minimum: const EdgeInsets.all(Space.lg),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (note != null) Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: Text(note!, style: context.text.bodySmall!.copyWith(color: context.colors.muted), textAlign: TextAlign.center)),
            child,
          ]),
        ),
      );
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
                Text(label, style: context.text.labelSmall!.copyWith(color: context.colors.muted)),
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

/// The university's logo and name.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 64, this.onDark = false});
  final double size;
  final bool onDark;
  @override
  Widget build(BuildContext context) {
    final color = onDark ? context.colors.onHeader : context.colors.text;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Image.asset(Brand.logoAsset, width: size, height: size, semanticLabel: Brand.logoIsOfficial ? context.l.universityLogo : context.l.placeholderLogo),
      const SizedBox(height: Space.md),
      Text(context.lang == 'ar' ? Brand.universityAr : Brand.universityEn, style: context.text.titleMedium!.copyWith(color: color)),
    ]);
  }
}

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(offlineProvider).value ?? false)) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity, color: context.colors.warningSoft, padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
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
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: () async {
          try {
            await onRefresh();
          } catch (e) {
            if (context.mounted) context.sayError(e);
          }
        },
        child: ListView(padding: padding ?? const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.huge), children: children),
      );
}
