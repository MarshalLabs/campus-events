import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

/// Flutter's own Arabic words for closing a sheet are "رفض", which also means
/// Reject, and "تمويه" (camouflage). TalkBack reads them, so say "Close" instead.
class ArabicMaterial extends LocalizationsDelegate<MaterialLocalizations> {
  const ArabicMaterial();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    await GlobalMaterialLocalizations.delegate.load(locale); // Loads the Arabic dates.
    return SynchronousFuture(_Words());
  }

  @override
  bool shouldReload(ArabicMaterial old) => false;
}

class _Words extends MaterialLocalizationAr {
  _Words()
      : super(
          fullYearFormat: intl.DateFormat.y('ar'), compactDateFormat: intl.DateFormat.yMd('ar'), shortDateFormat: intl.DateFormat.yMMMd('ar'), mediumDateFormat: intl.DateFormat.MMMEd('ar'),
          longDateFormat: intl.DateFormat.yMMMMEEEEd('ar'), yearMonthFormat: intl.DateFormat.yMMMM('ar'), shortMonthDayFormat: intl.DateFormat.MMMd('ar'),
          decimalFormat: intl.NumberFormat.decimalPattern('ar'), twoDigitZeroPaddedFormat: intl.NumberFormat('00', 'ar'),
        );
  @override
  String get modalBarrierDismissLabel => 'إغلاق';
  @override
  String get scrimLabel => 'خلفية الصفحة';
}
