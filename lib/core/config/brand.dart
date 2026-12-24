import 'dart:ui';

/// The only place that holds the university's name, logo and colours.
/// To add the official logo: put the file in assets/brand/, name it in pubspec.yaml and [logoAsset],
/// and set [approvedByUniversity] once the approval is written. See docs/founder/SETUP.md.
abstract final class Brand {
  static const appName = 'Campus Events';
  static const universityAr = 'جامعة العلوم التطبيقية الخاصة';
  static const universityEn = 'Applied Science Private University';

  /// The official file, once the university sends it. Never redraw or recolour it.
  static const String? logoAsset = null;

  /// Set to true only after written approval. Until then sign-in and About say
  /// "Student project, pilot version".
  static const approvedByUniversity = false;

  // Read from the university website's stylesheet. Not an official brand guide.
  static const blueDark = Color(0xFF25427A);
}
