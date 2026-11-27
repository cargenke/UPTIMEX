import 'package:intl/intl.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Kenyan conventions: 24-hour clock, day-month order.
abstract final class AppFormat {
  static String time(DateTime d) => DateFormat('HH:mm').format(d);
  static String headerDate(DateTime d) => DateFormat('EEEE d MMMM').format(d);
  static String shortDate(DateTime d) => DateFormat('d MMM yyyy').format(d);
}

/// Time-of-day greeting for the Today header.
String greeting(AppLocalizations l10n, String firstName, DateTime now) {
  final hasName = firstName.trim().isNotEmpty;
  final h = now.hour;
  if (h < 12) return hasName ? l10n.greetingMorning(firstName) : l10n.greetingMorningNoName;
  if (h < 17) return hasName ? l10n.greetingAfternoon(firstName) : l10n.greetingAfternoonNoName;
  return hasName ? l10n.greetingEvening(firstName) : l10n.greetingEveningNoName;
}
