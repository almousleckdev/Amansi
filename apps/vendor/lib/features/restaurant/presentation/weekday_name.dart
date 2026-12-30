import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

String weekdayName(BuildContext context, int weekday) =>
    DateFormat.EEEE(Localizations.localeOf(context).languageCode).format(DateTime(2024, 1, weekday));
