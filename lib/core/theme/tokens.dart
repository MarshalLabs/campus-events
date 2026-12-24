import 'package:material_ui/material_ui.dart';

import '../config/brand.dart';

/// Spacing on a 4-point grid.
abstract final class Space {
  static const double xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32, huge = 48;

  /// The side margin of every screen.
  static const double edge = 20;
  static const page = EdgeInsetsDirectional.symmetric(horizontal: edge);
}

abstract final class Corner {
  static const double sm = 10, md = 16, lg = 28;

  /// The bottom corners of an arch: normal and large.
  static const double foot = 14, footLarge = 20;
  static final small = BorderRadius.circular(sm), medium = BorderRadius.circular(md), large = BorderRadius.circular(lg);
  static const sheet = BorderRadius.vertical(top: Radius.circular(lg));
}

abstract final class Sizes {
  /// Smallest allowed touch target.
  static const double touch = 48;

  /// Height of the main button of a screen.
  static const double action = 56;
  static const double icon = 24, iconSmall = 20;
}

abstract final class Motion {
  static const quick = Duration(milliseconds: 150), normal = Duration(milliseconds: 250);
}

abstract final class Fonts {
  /// Zain is the typeface of the university website.
  static const display = 'Zain', body = 'IBMPlexSansArabic';
}

/// Colours by role. Widgets use these names and never a hex value.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background, required this.surface, required this.soft, required this.line, required this.text, required this.muted,
    required this.primary, required this.onPrimary, required this.tint, required this.onTint, required this.tintMuted,
    required this.card, required this.cardButton, required this.cardTrack, required this.accent, required this.onAccent,
    required this.track, required this.badge, required this.success, required this.successSoft, required this.warning,
    required this.warningSoft, required this.danger, required this.dangerSoft, required this.neutral, required this.neutralSoft,
  });

  /// The page, sheets above it, and quiet controls on it.
  final Color background, surface, soft, line, text, muted;

  /// Actions. [tint] is the light blue behind secondary buttons and the points panel.
  final Color primary, onPrimary, tint, onTint, tintMuted;

  /// The main card, at most one per screen, and what sits on it.
  final Color card, cardButton, cardTrack;

  /// Gold, for "Happening now" only.
  final Color accent, onAccent;

  /// A switch that is off, and the count on a tab.
  final Color track, badge;
  final Color success, successSoft, warning, warningSoft, danger, dangerSoft, neutral, neutralSoft;

  /// The same in both themes: text and buttons on the main card, and the full
  /// blue screens (step by step, check-in result).
  static const night = Color(0xFF1B3262), nightButton = Color(0xFF2B4680), onNight = Color(0xFFFFFFFF), onNightMuted = Color(0xFFD3DEF4), nightAccent = Color(0xFFF0B557), onNightOff = Color(0xFF8FA0C8);

  static const light = AppColors(
    background: Color(0xFFFFFFFF), surface: Color(0xFFFFFFFF), soft: Color(0xFFF4F5F7), line: Color(0xFFD9DDE5),
    text: Color(0xFF14171F), muted: Color(0xFF5A6170), primary: Brand.blueDark, onPrimary: Color(0xFFFFFFFF),
    tint: Color(0xFFE6EDFA), onTint: Brand.blueDark, tintMuted: Color(0xFF475066),
    card: night, cardButton: Color(0xFF35528F), cardTrack: Color(0xFF3A5590),
    accent: nightAccent, onAccent: Color(0xFF14171F), track: Color(0xFF808795), badge: Color(0xFFA32A22),
    success: Color(0xFF1B5E36), successSoft: Color(0xFFE3F3E8), warning: Color(0xFF6E4300), warningSoft: Color(0xFFFCEFD6),
    danger: Color(0xFF98261F), dangerSoft: Color(0xFFFBE7E5), neutral: Color(0xFF4A5160), neutralSoft: Color(0xFFF0F1F4),
  );

  static const dark = AppColors(
    background: Color(0xFF0E0F12), surface: Color(0xFF17191E), soft: Color(0xFF1F2228), line: Color(0xFF3A3E47),
    text: Color(0xFFF2F3F5), muted: Color(0xFFA3A9B5), primary: Color(0xFFA9C1F0), onPrimary: Color(0xFF10203F),
    tint: Color(0xFF24324F), onTint: Color(0xFFA9C1F0), tintMuted: Color(0xFFBCC7DE),
    card: Color(0xFF203765), cardButton: Color(0xFF35528F), cardTrack: Color(0xFF3A5590),
    accent: nightAccent, onAccent: Color(0xFF14171F), track: Color(0xFF7D8492), badge: Color(0xFFF5ACA6),
    success: Color(0xFF93D9AC), successSoft: Color(0xFF173B29), warning: Color(0xFFF3C77C), warningSoft: Color(0xFF43331A),
    danger: Color(0xFFF5ACA6), dangerSoft: Color(0xFF4A211F), neutral: Color(0xFFB9BFCA), neutralSoft: Color(0xFF272B32),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => other == null || t < 0.5 ? this : other;
}

extension ThemeX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;

  /// The person asked the phone for less movement.
  bool get still => MediaQuery.disableAnimationsOf(this);
}
