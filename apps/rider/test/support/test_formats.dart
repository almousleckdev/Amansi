import 'package:intl/intl.dart';

String frenchAmount(int amount) => '${NumberFormat.decimalPattern('fr').format(amount)} XOF';
