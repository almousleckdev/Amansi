import 'package:intl/intl.dart';

String formatKilometers(double kilometers, String localeName) => NumberFormat('0.0', localeName).format(kilometers);
