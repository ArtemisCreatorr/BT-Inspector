import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Date and time in the format of the current locale, e.g. "02.12.2026 17:46".
String formatDateTime(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMd(locale).add_Hm().format(value);
}
