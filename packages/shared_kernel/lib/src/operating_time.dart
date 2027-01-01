import 'package:intl/intl.dart';

DateTime operatingTime(DateTime instant) => instant.toUtc();

DateTime operatingDay(DateTime instant) {
  final local = operatingTime(instant);
  return DateTime.utc(local.year, local.month, local.day);
}

String formatOperatingDate(DateTime day) => DateFormat('yyyy-MM-dd').format(day);

String formatOperatingTime(DateTime instant) => DateFormat('HH:mm').format(operatingTime(instant));
