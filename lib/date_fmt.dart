import 'l10n.dart';

class Dates {
  const Dates(this.lang);

  final Lang lang;

  static const List<String> _arWeekdays = <String>[
    'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
  ];
  static const List<String> _enWeekdays = <String>[
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];
  static const List<String> _arMonths = <String>[
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  static const List<String> _enMonths = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String weekday(DateTime d) =>
      lang == Lang.ar ? _arWeekdays[d.weekday - 1] : _enWeekdays[d.weekday - 1];

  String month(DateTime d) =>
      lang == Lang.ar ? _arMonths[d.month - 1] : _enMonths[d.month - 1];

  String dayMonth(DateTime d) => '${d.day} ${month(d)}';

  String long(DateTime d) => '${weekday(d)}، ${d.day} ${month(d)}';

  String clock(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final suffix = d.hour >= 12 ? (lang == Lang.ar ? 'م' : 'PM') : (lang == Lang.ar ? 'ص' : 'AM');
    return '$h:$m $suffix';
  }

  String weekdayShort(DateTime d) {
    final name = weekday(d);
    return name.length > 3 && lang == Lang.en ? name : name;
  }
}
