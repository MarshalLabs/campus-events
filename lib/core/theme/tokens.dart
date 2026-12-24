import 'package:material_ui/material_ui.dart';

import '../config/brand.dart';

/// Spacing on a 4-point grid.
abstract final class Space {
  static const double xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32, huge = 48;
  static const page = EdgeInsetsDirectional.symmetric(horizontal: lg);
}

abstract final class Corner {
  static const double sm = 6, md = 10, lg = 16;
  static final small = BorderRadius.circular(sm), medium = BorderRadius.circular(md), large = BorderRadius.circular(lg);
}

abstract final class Sizes {
  /// Smallest allowed touch target.
  static const double touch = 48;
  static const double icon = 24, iconSmall = 18, timeRail = 64;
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
    required this.primary, required this.onPrimary, required this.header, required this.onHeader, required this.onHeaderMuted,
    required this.accent, required this.onAccent, required this.success, required this.successSoft, required this.warning,
    required this.warningSoft, required this.danger, required this.dangerSoft,
  });

  final Color background, surface, soft, line, text, muted, primary, onPrimary, header, onHeader, onHeaderMuted, accent, onAccent;
  final Color success, successSoft, warning, warningSoft, danger, dangerSoft;

  static const light = AppColors(
    background: Color(0xFFF5F7FB), surface: Color(0xFFFFFFFF), soft: Color(0xFFE6ECF7), line: Color(0xFFCDD7E8),
    text: Color(0xFF1B2B4B), muted: Color(0xFF52607C), primary: Brand.blueDark, onPrimary: Color(0xFFFFFFFF),
    header: Brand.blueDark, onHeader: Color(0xFFFFFFFF), onHeaderMuted: Color(0xFFCBD8F0),
    accent: Brand.gold, onAccent: Color(0xFF1B2B4B), success: Color(0xFF1A6638), successSoft: Color(0xFFDDF1E4),
    warning: Color(0xFF754A00), warningSoft: Color(0xFFFBEBD0), danger: Color(0xFFA32E27), dangerSoft: Color(0xFFF9E3E1),
  );

  static const dark = AppColors(
    background: Color(0xFF0F1A30), surface: Color(0xFF182544), soft: Color(0xFF24355E), line: Color(0xFF3A4E7C),
    text: Color(0xFFEAF0FB), muted: Color(0xFFAEBBD5), primary: Color(0xFFA9C1F0), onPrimary: Color(0xFF10203F),
    header: Color(0xFF152347), onHeader: Color(0xFFFFFFFF), onHeaderMuted: Color(0xFFBCCAE6),
    accent: Color(0xFFF0B557), onAccent: Color(0xFF1B2B4B), success: Color(0xFF93D9AC), successSoft: Color(0xFF173B29),
    warning: Color(0xFFF3C77C), warningSoft: Color(0xFF43331A), danger: Color(0xFFF5ACA6), dangerSoft: Color(0xFF4A211F),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => other == null || t < 0.5 ? this : other;
}

extension ThemeX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
