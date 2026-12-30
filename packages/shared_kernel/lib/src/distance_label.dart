import 'package:intl/intl.dart';

String distanceLabel(int meters, String localeName) {
  if (meters < 1000) return '$meters m';
  final kilometers = NumberFormat('0.0', localeName).format(meters / 1000);
  return '$kilometers km';
}
