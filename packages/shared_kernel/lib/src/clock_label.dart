import 'package:intl/intl.dart';

String clockLabel(DateTime time, String localeName) => DateFormat.Hm(localeName).format(time.toLocal());
