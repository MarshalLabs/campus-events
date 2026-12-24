import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? AppColors.light : AppColors.dark;
  TextStyle display(double size, [FontWeight w = FontWeight.w700]) =>
      TextStyle(fontFamily: Fonts.display, fontSize: size, height: 1.25, fontWeight: w, color: c.text);
  TextStyle body(double size, [FontWeight w = FontWeight.w400]) =>
      TextStyle(fontFamily: Fonts.body, fontSize: size, height: 1.5, fontWeight: w, color: c.text);
  final text = TextTheme(
    displaySmall: display(34, FontWeight.w800), headlineMedium: display(28, FontWeight.w800), headlineSmall: display(24, FontWeight.w800),
    titleLarge: display(21), titleMedium: display(18), titleSmall: body(14, FontWeight.w600),
    bodyLarge: body(16), bodyMedium: body(14.5), bodySmall: body(13),
    labelLarge: body(15, FontWeight.w600), labelMedium: body(13, FontWeight.w600), labelSmall: body(12, FontWeight.w500),
  );
  final scheme = ColorScheme(
    brightness: brightness, primary: c.primary, onPrimary: c.onPrimary, secondary: c.accent, onSecondary: c.onAccent,
    error: c.danger, onError: c.surface, surface: c.surface, onSurface: c.text, onSurfaceVariant: c.muted, outline: c.line,
    outlineVariant: c.line, primaryContainer: c.soft, onPrimaryContainer: c.text, secondaryContainer: c.soft, onSecondaryContainer: c.text,
    surfaceContainerHighest: c.soft, surfaceContainerHigh: c.surface, surfaceContainer: c.surface, surfaceContainerLow: c.surface,
  );
  const touch = Size(Sizes.touch, Sizes.touch);
  final buttonShape = RoundedRectangleBorder(borderRadius: Corner.medium);
  const buttonPadding = EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.md);
  OutlineInputBorder border(Color color, [double w = 1]) =>
      OutlineInputBorder(borderRadius: Corner.medium, borderSide: BorderSide(color: color, width: w));
  return ThemeData(
    brightness: brightness, colorScheme: scheme, extensions: [c], textTheme: text, fontFamily: Fonts.body,
    scaffoldBackgroundColor: c.background, dividerTheme: DividerThemeData(color: c.line, space: 1, thickness: 1),
    splashFactory: InkRipple.splashFactory,
    appBarTheme: AppBarTheme(backgroundColor: c.background, foregroundColor: c.text, elevation: 0, scrolledUnderElevation: 0,
        centerTitle: false, titleTextStyle: text.titleLarge),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: touch, shape: buttonShape, padding: buttonPadding, textStyle: text.labelLarge)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: touch, shape: buttonShape, padding: buttonPadding,
        side: BorderSide(color: c.primary), foregroundColor: c.primary, textStyle: text.labelLarge)),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: touch, shape: buttonShape, foregroundColor: c.primary, textStyle: text.labelLarge)),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: touch)),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: c.surface, border: border(c.line), enabledBorder: border(c.muted),
        focusedBorder: border(c.primary, 2), errorBorder: border(c.danger), focusedErrorBorder: border(c.danger, 2), errorMaxLines: 4, helperMaxLines: 4,
        labelStyle: body(15).copyWith(color: c.muted), hintStyle: body(15).copyWith(color: c.muted), errorStyle: body(13).copyWith(color: c.danger)),
    chipTheme: ChipThemeData(backgroundColor: c.surface, selectedColor: c.primary, side: BorderSide(color: c.muted), shape: RoundedRectangleBorder(borderRadius: Corner.small),
        labelStyle: text.labelMedium!.copyWith(color: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? c.onPrimary : c.text)), checkmarkColor: c.onPrimary, showCheckmark: true,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.sm)),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: c.surface, indicatorColor: c.soft, elevation: 0, height: 72,
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall!),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.primary : c.muted))),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.surface, showDragHandle: true, dragHandleColor: c.muted,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Corner.lg)))),
    dialogTheme: DialogThemeData(backgroundColor: c.surface, shape: RoundedRectangleBorder(borderRadius: Corner.large), titleTextStyle: text.titleLarge, contentTextStyle: text.bodyMedium),
    snackBarTheme: SnackBarThemeData(backgroundColor: c.text, contentTextStyle: text.bodyMedium!.copyWith(color: c.background), behavior: SnackBarBehavior.floating),
    listTileTheme: ListTileThemeData(iconColor: c.muted, titleTextStyle: text.bodyLarge, subtitleTextStyle: text.bodySmall!.copyWith(color: c.muted), minVerticalPadding: Space.md),
    switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onPrimary : c.muted),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : c.surface),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : c.muted)),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
  );
}
