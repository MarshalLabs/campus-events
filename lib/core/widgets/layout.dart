import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../art/art.dart';
import '../art/icons.dart';
import '../theme/tokens.dart';
import 'ui.dart';

/// Header of a tab: the account button, a title with one quiet line, one action.
class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.leading, required this.title, this.sub, this.action});
  final Widget leading;
  final String title;
  final String? sub;
  final Widget? action;
  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.edge, Space.md, Space.edge, Space.lg),
          child: Row(children: [
            leading,
            const SizedBox(width: Space.md),
            Expanded(child: MergeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(header: true, headingLevel: 1, child: Text(title, style: context.text.titleLarge)),
              if (sub != null) Text(sub!, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
            ]))),
            if (action != null) ...[const SizedBox(width: Space.md), action!],
          ]),
        ),
      );
}

/// A round 48 x 48 button on a quiet circle.
class CircleAction extends StatelessWidget {
  const CircleAction({super.key, required this.icon, required this.tooltip, required this.onPressed, this.background, this.foreground});
  final Object icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? background, foreground;
  @override
  Widget build(BuildContext context) => IconButton(
      onPressed: onPressed, tooltip: tooltip, style: IconButton.styleFrom(backgroundColor: background ?? context.colors.soft, foregroundColor: foreground ?? context.colors.text, minimumSize: const Size.square(Sizes.touch)), icon: iconFor(icon, size: 24));
}

/// Two or three views of one screen, as large words. The chosen one is black and bigger.
class WordTabs extends StatelessWidget {
  const WordTabs({super.key, required this.labels, required this.selected, required this.onChanged});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.edge),
        child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: Space.xs, children: [
          for (final (i, t) in labels.indexed)
            Semantics(
              selected: i == selected, button: true, inMutuallyExclusiveGroup: true,
              child: InkWell(
                onTap: () => onChanged(i), borderRadius: Corner.small,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Sizes.touch),
                    child: Align(alignment: AlignmentDirectional.centerStart, widthFactor: 1, heightFactor: 1, child: Text(t, style: i == selected ? context.text.titleLarge : context.text.titleMedium!.copyWith(fontSize: 18, color: context.colors.muted))),
                  ),
                ),
              ),
            ),
        ]),
      );
}

/// Keeps "4:00 PM" on one line.
final _clock = RegExp(r'(:\d\d) (ص|م|AM|PM)');

/// One line of any list: arch picture, title, a line of facts, a quiet line, and
/// at most one status.
class PictureRow extends StatelessWidget {
  const PictureRow({super.key, required this.picture, required this.title, this.line, this.quiet, this.status, this.onTap, this.trailing, this.padding = const EdgeInsets.symmetric(horizontal: Space.edge, vertical: 6)});
  final Widget picture;
  final String title;
  final String? line, quiet;
  final Widget? status, trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) {
    final large = context.largeText;
    final words = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: context.text.titleMedium),
      if (line != null && line!.isNotEmpty) Text(line!.replaceAllMapped(_clock, (m) => '${m[1]}\u00A0${m[2]}'), style: context.text.bodyMedium),
      if (quiet != null && quiet!.isNotEmpty) Text(quiet!, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
      if (large && status != null) Padding(padding: const EdgeInsets.only(top: Space.xs), child: status),
    ]);
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: Row(children: [
              picture,
              const SizedBox(width: 14),
              Expanded(child: words),
              if (!large && status != null) Padding(padding: const EdgeInsetsDirectional.only(start: Space.sm), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 142), child: status)),
              ?trailing,
            ]),
          ),
        ),
      ),
    );
  }
}

/// The one dark blue card. At most one per screen.
class MainCard extends StatelessWidget {
  const MainCard({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        child: Material(color: context.colors.card, borderRadius: Corner.large, clipBehavior: Clip.antiAlias, child: child),
      );
}

/// Buttons on the main card and on full blue screens: white, or a lighter blue.
class CardButton extends StatelessWidget {
  const CardButton({super.key, required this.label, required this.onPressed, this.icon, this.strong = true, this.background});
  final String label;
  final Object? icon;
  final bool strong;
  final Color? background;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? Colors.transparent : strong ? AppColors.onNight : background ?? context.colors.cardButton),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? AppColors.onNightOff : strong ? AppColors.night : AppColors.onNight),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm)),
          side: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.focused) ? const BorderSide(color: AppColors.nightAccent, width: 3) : BorderSide.none),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[iconFor(icon!, size: 22, color: strong ? AppColors.night : AppColors.onNight), const SizedBox(width: Space.sm)],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ]),
      );
}

/// Two buttons side by side; one above the other when the text is large.
class ButtonPair extends StatelessWidget {
  const ButtonPair({super.key, required this.first, required this.second, this.firstFlex = 1, this.secondFlex = 1, this.gap = 10});
  final Widget first, second;
  final int firstFlex, secondFlex;
  final double gap;
  @override
  Widget build(BuildContext context) => context.largeText
      ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [secondFlex > firstFlex ? second : first, SizedBox(height: gap), secondFlex > firstFlex ? first : second])
      : Row(children: [Expanded(flex: firstFlex, child: first), SizedBox(width: gap), Expanded(flex: secondFlex, child: second)]);
}

/// How much of something is done, drawn along an arch. Fills once when it appears.
class ArchProgress extends StatelessWidget {
  const ArchProgress({super.key, required this.value, required this.label, this.sub});

  /// From 0 to 1.
  final double value;
  final String label;
  final String? sub;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: context.still ? value : 0, end: value.clamp(0, 1).toDouble()), duration: context.still ? Duration.zero : Motion.normal, curve: Curves.easeOut,
        builder: (context, v, child) => CustomPaint(painter: _ArchLine(v, context.colors.cardTrack, AppColors.onNight), child: child),
        child: SizedBox(
          width: 168, height: 156,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 40, 22, 0),
            child: FittedBox(fit: BoxFit.scaleDown, child: Column(children: [
              Text(label, style: context.text.displayLarge!.copyWith(fontSize: 60, height: 1, color: AppColors.onNight)),
              if (sub != null) Text(sub!, style: context.text.bodyMedium!.copyWith(color: AppColors.onNightMuted)),
            ])),
          ),
        ),
      );
}

class _ArchLine extends CustomPainter {
  const _ArchLine(this.value, this.track, this.fill);
  final double value;
  final Color track, fill;
  @override
  void paint(Canvas canvas, Size size) {
    final line = Path()
      ..moveTo(14, 150)
      ..lineTo(14, 84)
      ..arcToPoint(const Offset(154, 84), radius: const Radius.circular(70))
      ..lineTo(154, 150);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(line, p..color = track);
    if (value <= 0) return;
    final m = line.computeMetrics().first;
    canvas.drawPath(m.extractPath(0, m.length * value), p..color = fill);
  }

  @override
  bool shouldRepaint(_ArchLine o) => o.value != value || o.track != track;
}

/// A label and a value on one line; stacked when the text is large.
class FactLine extends StatelessWidget {
  const FactLine(this.label, this.value, {super.key});
  final String label, value;
  @override
  Widget build(BuildContext context) {
    final l = Text(label, style: context.text.bodyLarge!.copyWith(color: context.colors.muted)), v = Text(value, style: context.text.bodyLarge);
    return MergeSemantics(child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: context.largeText ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [l, v]) : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 104, child: l), Expanded(child: v)]),
    ));
  }
}

/// A row that opens something: an icon, a label, an optional second line.
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.icon, required this.label, this.sub, required this.onTap, this.trailing, this.danger = false});
  final Object icon;
  final String label;
  final String? sub;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;
  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero, onTap: onTap,
        leading: iconFor(icon, size: 24, color: danger ? context.colors.danger : context.colors.primary),
        title: Text(label, style: danger ? context.text.bodyLarge!.copyWith(color: context.colors.danger) : null), subtitle: sub == null ? null : Text(sub!),
        trailing: trailing ?? (danger || onTap == null ? null : LineIcon(GateIcon.forward, color: context.colors.muted)),
      );
}

/// The arch with the first letter of a name.
class LetterArch extends StatelessWidget {
  const LetterArch(this.name, {super.key, this.size = Sizes.touch}) : image = null, _arch = true;

  /// A club or a report. The arch is kept for people, and it would cut the corners of a logo.
  const LetterArch.square(this.name, {super.key, this.size = Sizes.touch, this.image}) : _arch = false;
  final bool _arch;
  final String name;
  final String? image;
  final double size;

  /// "نادي" starts the Arabic name of every club, so it says nothing.
  String get _letter => name.trim().replaceFirst(RegExp(r'^نادي\s+(ال)?'), '').characters.firstOrNull ?? '';
  @override
  Widget build(BuildContext context) {
    final inside = ColoredBox(
          color: context.colors.tint,
          child: image != null
              ? Image.network(image!, fit: BoxFit.cover, excludeFromSemantics: true, errorBuilder: (_, _, _) => const SizedBox.shrink())
              : Center(child: ExcludeSemantics(child: MediaQuery.withNoTextScaling(child: Text(_letter, style: context.text.titleLarge!.copyWith(fontSize: size * .46, height: 1.2, color: context.colors.onTint))))),
    );
    return _arch ? Arch(width: size, height: size, foot: Corner.sm, child: inside) : ClipRRect(borderRadius: BorderRadius.circular(size / 4), child: SizedBox.square(dimension: size, child: inside));
  }
}

/// The back button over a picture that fills the top of a screen.
/// A page with buttons floating over its picture. TalkBack reads the buttons first,
/// as they are at the top, although they are drawn last.
class UnderButtons extends StatelessWidget {
  const UnderButtons({super.key, required this.page, required this.buttons});
  final Widget page, buttons;
  @override
  Widget build(BuildContext context) => Stack(children: [
        Semantics(container: true, explicitChildNodes: true, sortKey: const OrdinalSortKey(1), child: page),
        Semantics(container: true, explicitChildNodes: true, sortKey: const OrdinalSortKey(0), child: buttons),
      ]);
}

class FloatingBack extends StatelessWidget {
  const FloatingBack({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: Align(
          alignment: AlignmentDirectional.topStart, heightFactor: 1,
          child: Padding(padding: const EdgeInsets.all(Space.lg), child: BackCircle(background: context.colors.background)),
        ),
      );
}

class BackCircle extends StatelessWidget {
  const BackCircle({super.key, this.background});
  final Color? background;
  @override
  Widget build(BuildContext context) => CircleAction(icon: GateIcon.back, tooltip: MaterialLocalizations.of(context).backButtonTooltip, background: background, onPressed: () {
        // Opened straight from a link, there is nothing under this page: go to the first tab.
        final nav = Navigator.of(context);
        nav.canPop() ? nav.maybePop() : context.go('/splash');
      });
}

/// A page that opens with a large picture and continues on a sheet over it.
class SceneSheet extends StatelessWidget {
  const SceneSheet({super.key, required this.scene, required this.children, this.onRefresh, this.height = 330});
  final Widget scene;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final double height;
  @override
  Widget build(BuildContext context) {
    final page = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Stack(children: [
        SizedBox(height: height, width: double.infinity, child: scene),
        Padding(
          padding: EdgeInsets.only(top: height - 26),
          child: Material(
            color: context.colors.background, borderRadius: Corner.sheet,
            child: Padding(padding: const EdgeInsets.fromLTRB(Space.edge, 22, Space.edge, Space.xl), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
          ),
        ),
      ]),
    );
    return onRefresh == null ? page : RefreshIndicator(onRefresh: () => onRefresh!().catchError((Object e) => context.mounted ? context.sayError(e) : null), child: page);
  }
}

/// The top of a page that is not a tab: back, a title, one quiet line, one action.
/// A whole page with the usual header, for screens outside the tabs.
class PlainPage extends StatelessWidget {
  const PlainPage({super.key, required this.title, required this.body, this.bottomNavigationBar, this.back = true});
  final String title;
  final Widget body;
  final Widget? bottomNavigationBar;
  final bool back;
  @override
  Widget build(BuildContext context) => Scaffold(body: Column(children: [PageHeader(title: title, back: back), Expanded(child: body)]), bottomNavigationBar: bottomNavigationBar);
}

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.sub, this.action, this.back = true});
  final bool back;
  final String title;
  final String? sub;
  final Widget? action;
  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md),
          child: Row(children: [
            if (back) ...[const BackCircle(), const SizedBox(width: Space.md)] else const SizedBox(width: Space.xs),
            Expanded(child: MergeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(header: true, headingLevel: 1, child: Text(title, style: context.text.headlineSmall)),
              if (sub != null && sub!.isNotEmpty) Text(sub!, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
            ]))),
            if (action != null) ...[const SizedBox(width: Space.sm), action!],
          ]),
        ),
      );
}
