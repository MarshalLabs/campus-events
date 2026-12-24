import 'package:material_ui/material_ui.dart';

import '../art/icons.dart';
import 'tokens.dart';

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? AppColors.light : AppColors.dark;
  TextStyle display(double size, double height, [FontWeight w = FontWeight.w800]) =>
      TextStyle(fontFamily: Fonts.display, fontSize: size, height: height, fontWeight: w, color: c.text);
  TextStyle body(double size, [FontWeight w = FontWeight.w400]) =>
      TextStyle(fontFamily: Fonts.body, fontSize: size, height: 1.55, fontWeight: w, color: c.text);
  final text = TextTheme(
    displayLarge: display(72, .85), displayMedium: display(38, 1.2), displaySmall: display(34, 1.15),
    headlineLarge: display(32, 1.2), headlineMedium: display(27, 1.2), headlineSmall: display(24, 1.25),
    titleLarge: display(22, 1.25), titleMedium: display(19, 1.3, FontWeight.w700), titleSmall: body(16, FontWeight.w600),
    bodyLarge: body(16), bodyMedium: body(15), bodySmall: body(14),
    labelLarge: body(16, FontWeight.w600), labelMedium: body(14, FontWeight.w600), labelSmall: body(14, FontWeight.w500),
  );
  final scheme = ColorScheme(
    brightness: brightness, primary: c.primary, onPrimary: c.onPrimary, secondary: c.primary, onSecondary: c.onPrimary,
    error: c.danger, onError: c.surface, surface: c.surface, onSurface: c.text, onSurfaceVariant: c.muted, outline: c.muted,
    outlineVariant: c.line, primaryContainer: c.tint, onPrimaryContainer: c.text, secondaryContainer: c.tint, onSecondaryContainer: c.text,
    surfaceContainerHighest: c.soft, surfaceContainerHigh: c.surface, surfaceContainer: c.surface, surfaceContainerLow: c.surface,
  );
  const buttonPadding = EdgeInsets.symmetric(horizontal: Space.edge, vertical: Space.sm);
  // A ring that shows on any colour when someone moves with a keyboard or switch.
  final focusRing = WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.focused) ? BorderSide(color: c.text, width: 3) : BorderSide.none);
  ButtonStyle button(Color bg, Color fg, {double height = 52}) => ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(Sizes.touch, height)), shape: const WidgetStatePropertyAll(StadiumBorder()), padding: const WidgetStatePropertyAll(buttonPadding),
      textStyle: WidgetStatePropertyAll(text.labelLarge), elevation: const WidgetStatePropertyAll(0), side: focusRing,
      backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? c.soft : bg),
      foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? c.muted : fg));
  OutlineInputBorder border(Color color, [double w = 1]) => OutlineInputBorder(borderRadius: Corner.medium, borderSide: BorderSide(color: color, width: w));
  return ThemeData(
    brightness: brightness, colorScheme: scheme, extensions: [c], textTheme: text, fontFamily: Fonts.body,
    scaffoldBackgroundColor: c.background, dividerTheme: DividerThemeData(color: c.line, space: 1, thickness: 1),
    splashFactory: InkRipple.splashFactory, focusColor: c.primary.withValues(alpha: .28),
    appBarTheme: AppBarTheme(backgroundColor: c.background, foregroundColor: c.text, elevation: 0, scrolledUnderElevation: 0, toolbarHeight: 72, titleSpacing: Space.edge,
        centerTitle: false, titleTextStyle: text.headlineSmall, actionsPadding: const EdgeInsetsDirectional.only(end: Space.sm)),
    actionIconTheme: ActionIconThemeData(backButtonIconBuilder: (_) => const LineIcon(GateIcon.back), closeButtonIconBuilder: (_) => const LineIcon(GateIcon.close)),
    filledButtonTheme: FilledButtonThemeData(style: button(c.primary, c.onPrimary, height: Sizes.action)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: button(c.tint, c.onTint)),
    textButtonTheme: TextButtonThemeData(style: button(Colors.transparent, c.primary, height: Sizes.touch).copyWith(backgroundColor: const WidgetStatePropertyAll(Colors.transparent), padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Space.md)))),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size.square(Sizes.touch), foregroundColor: c.text).copyWith(side: focusRing)),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: c.surface, border: border(c.muted), enabledBorder: border(c.muted), disabledBorder: border(c.line),
        focusedBorder: border(c.primary, 2), errorBorder: border(c.danger), focusedErrorBorder: border(c.danger, 2), errorMaxLines: 4, helperMaxLines: 4,
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.lg),
        labelStyle: text.bodyLarge!.copyWith(color: c.muted), hintStyle: text.bodyLarge!.copyWith(color: c.muted), helperStyle: text.bodySmall!.copyWith(color: c.muted), errorStyle: text.bodySmall!.copyWith(color: c.danger)),
    chipTheme: ChipThemeData(backgroundColor: c.neutralSoft, selectedColor: c.primary, side: BorderSide.none, shape: const StadiumBorder(),
        labelStyle: text.bodyMedium!.copyWith(fontWeight: FontWeight.w500, color: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? c.onPrimary : c.text)), showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.md)),
    segmentedButtonTheme: SegmentedButtonThemeData(style: ButtonStyle(minimumSize: const WidgetStatePropertyAll(Size.fromHeight(Sizes.touch)), side: const WidgetStatePropertyAll(BorderSide.none), textStyle: WidgetStatePropertyAll(text.labelMedium),
        backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : c.neutralSoft), foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onPrimary : c.text))),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: c.background, indicatorColor: Colors.transparent, elevation: 0, height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(fontFamily: Fonts.body, fontSize: 12, height: 1.4, fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400, color: s.contains(WidgetState.selected) ? c.primary : c.muted)),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(size: 26, color: s.contains(WidgetState.selected) ? c.primary : c.muted))),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.surface, elevation: 0, showDragHandle: true, dragHandleColor: c.muted, shape: const RoundedRectangleBorder(borderRadius: Corner.sheet)),
    dialogTheme: DialogThemeData(backgroundColor: c.surface, elevation: 0, shape: RoundedRectangleBorder(borderRadius: Corner.large), titleTextStyle: text.titleLarge, contentTextStyle: text.bodyLarge),
    snackBarTheme: SnackBarThemeData(backgroundColor: c.text, elevation: 0, contentTextStyle: text.bodyMedium!.copyWith(color: c.background), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: Corner.medium)),
    listTileTheme: ListTileThemeData(contentPadding: Space.page, iconColor: c.muted, titleTextStyle: text.bodyLarge, subtitleTextStyle: text.bodySmall!.copyWith(color: c.muted), minVerticalPadding: Space.md, minTileHeight: Sizes.action),
    // Holding a tab shows its name large, for people who cannot read 12-point text.
    tooltipTheme: TooltipThemeData(decoration: BoxDecoration(color: c.text, borderRadius: Corner.medium), padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md), textStyle: text.titleLarge!.copyWith(color: c.background)),
    switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onPrimary : Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : c.track),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent), thumbIcon: const WidgetStatePropertyAll(Icon(Icons.circle, color: Colors.transparent))),
    badgeTheme: BadgeThemeData(backgroundColor: c.badge, textColor: c.background, textStyle: text.labelSmall!.copyWith(fontSize: 12, fontWeight: FontWeight.w600, height: 1.2), largeSize: 20, padding: const EdgeInsets.symmetric(horizontal: 6)),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
  );
}
