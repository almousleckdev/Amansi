import 'package:intl/intl.dart';

String arrivalClock(int hourUtc, int minute) =>
    DateFormat.Hm('fr').format(DateTime.utc(2026, 10, 5, hourUtc, minute).toLocal());
