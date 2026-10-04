import 'package:intl/intl.dart';

DateTime operatingTime(DateTime instant) => instant.toUtc();

String formatOperatingDate(DateTime day) => DateFormat('yyyy-MM-dd').format(day);

String formatOperatingTime(DateTime instant) => DateFormat('HH:mm').format(operatingTime(instant));
