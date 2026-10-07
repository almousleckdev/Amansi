import 'package:flutter/material.dart';

String describeNotificationTime(BuildContext context, DateTime moment, DateTime now) {
  final localizations = MaterialLocalizations.of(context);
  final local = moment.toLocal();
  final sameDay = local.year == now.year && local.month == now.month && local.day == now.day;
  final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: true);
  return sameDay ? time : '${localizations.formatShortDate(local)}, $time';
}
