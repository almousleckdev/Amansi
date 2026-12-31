import 'package:intl/intl.dart';

String percentLabel(int basisPoints, String localeName) =>
    NumberFormat.decimalPattern(localeName).format(basisPoints / 100);
