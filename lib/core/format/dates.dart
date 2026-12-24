/// Dates in Asia/Amman. Jordan has stayed on UTC+3 all year since 2022.
///
/// Arabic uses the month names of Jordan (كانون الأول, not ديسمبر). Digits stay
/// 0-9 in both languages, because students copy them onto forms beside their
/// university number.
class Dates {
  const Dates(this.lang);
  final String lang;
  bool get _ar => lang == 'ar';

  static const _monthsAr = ['كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول'];
  static const _monthsEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  static const _daysAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _daysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  static DateTime amman(DateTime t) => t.toUtc().add(const Duration(hours: 3));

  /// The instant for a wall-clock time in Amman.
  static DateTime fromAmman(int y, int m, int d, [int h = 0, int min = 0]) => DateTime.utc(y, m, d, h - 3, min);
  static DateTime dayStart(DateTime t) {
    final a = amman(t);
    return fromAmman(a.year, a.month, a.day);
  }

  static bool sameDay(DateTime a, DateTime b) => dayStart(a) == dayStart(b);

  String month(DateTime t) => (_ar ? _monthsAr : _monthsEn)[amman(t).month - 1];
  String weekday(DateTime t) => (_ar ? _daysAr : _daysEn)[amman(t).weekday - 1];

  /// الجمعة / Fri, for narrow places.
  String shortDay(DateTime t) => _ar ? weekday(t) : weekday(t).substring(0, 3);

  /// Today, then "Saturday 26" for the coming week, then the whole date.
  String near(DateTime t, DateTime now) {
    final days = dayStart(t).difference(dayStart(now)).inDays;
    return days == 0 ? (_ar ? 'اليوم' : 'Today') : days > 0 && days < 7 ? '${_ar ? weekday(t) : shortDay(t)} ${amman(t).day}' : date(t);
  }

  /// Like [near], with the year for a date further away.
  String nearFull(DateTime t, DateTime now) {
    final days = dayStart(t).difference(dayStart(now)).inDays;
    return days >= 0 && days < 7 ? near(t, now) : fullDate(t);
  }

  /// "3 January", or "3 January 2027" when it is not this year.
  String dayMonthOf(DateTime t, DateTime now) => amman(t).year == amman(now).year ? dayMonth(t) : '${dayMonth(t)} ${amman(t).year}';

  String dayMonth(DateTime t) => '${amman(t).day} ${month(t)}';

  /// 10:30 ص / 10:30 AM
  String time(DateTime t) {
    final a = amman(t);
    final h = a.hour % 12 == 0 ? 12 : a.hour % 12;
    return '$h:${a.minute.toString().padLeft(2, '0')} ${_ar ? (a.hour < 12 ? 'ص' : 'م') : (a.hour < 12 ? 'AM' : 'PM')}';
  }

  String date(DateTime t) => '${weekday(t)}${_ar ? '،' : ','} ${amman(t).day} ${month(t)}';
  String fullDate(DateTime t) => '${date(t)} ${amman(t).year}';

  /// 24/12/2026, as written on paper forms.
  String numeric(DateTime t) {
    final a = amman(t);
    return '${a.day.toString().padLeft(2, '0')}/${a.month.toString().padLeft(2, '0')}/${a.year}';
  }

  String range(DateTime from, DateTime to) => sameDay(from, to) ? '${time(from)} – ${time(to)}' : '${time(from)} – ${date(to)}${_ar ? '،' : ','} ${time(to)}';
}
