import 'dart:ui';

/// The only place that holds the university's name, logo and colours.
/// To add the official logo: put the file in assets/brand/ and change [logoAsset]
/// and [logoIsOfficial]. See docs/founder/SETUP.md.
abstract final class Brand {
  static const appName = 'Campus Events';
  static const universityAr = 'جامعة العلوم التطبيقية الخاصة';
  static const universityEn = 'Applied Science Private University';

  static const logoAsset = 'assets/brand/logo_placeholder.png';
  static const logoIsOfficial = false;

  /// Set to true only after written approval. Until then sign-in and About say
  /// "Student project, pilot version".
  static const approvedByUniversity = false;

  // Read from the university website's stylesheet. Not an official brand guide.
  static const blueDark = Color(0xFF25427A);
  static const blue = Color(0xFF37538B);
  static const blueLight = Color(0xFF4569B0);
  static const gold = Color(0xFFE7A33C);
}
