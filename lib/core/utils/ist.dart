import 'package:intl/intl.dart';

/// IST helpers. The server decides every cutoff and lockout; these are only for showing dates.
/// Dates travel as "YYYY-MM-DD" strings, exactly as the backend sends them.
/// Formatting follows Intl.defaultLocale, which the app sets to the chosen language.

const Duration istOffset = Duration(hours: 5, minutes: 30);

String _two(int n) => n.toString().padLeft(2, '0');

String formatDateKey(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// Today's calendar date in IST, regardless of the phone's own time zone.
String istToday([DateTime? nowUtc]) {
  final ist = (nowUtc ?? DateTime.now().toUtc()).add(istOffset);
  return '${ist.year}-${_two(ist.month)}-${_two(ist.day)}';
}

int istHour([DateTime? nowUtc]) => (nowUtc ?? DateTime.now().toUtc()).add(istOffset).hour;

DateTime parseDateKey(String date) {
  final p = date.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

String addDays(String date, int days) => formatDateKey(parseDateKey(date).add(Duration(days: days)));

/// "Tue, 8 Dec"
String friendlyDate(String date) => DateFormat('EEE, d MMM').format(parseDateKey(date));

/// "8 Dec 2026"
String longDate(String date) => DateFormat('d MMM yyyy').format(parseDateKey(date));

/// "December 2026"
String monthTitle(DateTime d) => DateFormat('MMMM yyyy').format(d);

/// 12-hour clock time of an epoch-ms instant, in IST (e.g. "6:55 AM").
String istClock(int epochMs) => DateFormat('h:mm a').format(DateTime.fromMillisecondsSinceEpoch(epochMs, isUtc: true).add(istOffset));

String istDateTime(int epochMs) => DateFormat('d MMM, h:mm a').format(DateTime.fromMillisecondsSinceEpoch(epochMs, isUtc: true).add(istOffset));

String monthKey(DateTime d) => '${d.year}-${_two(d.month)}';
