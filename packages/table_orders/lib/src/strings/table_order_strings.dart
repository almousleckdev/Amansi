import 'package:flutter/widgets.dart';

import '../table_order_status.dart';
import '../table_payment.dart';
import 'english_table_order_strings.dart';
import 'french_table_order_strings.dart';

abstract class TableOrderStrings {
  const TableOrderStrings();

  static TableOrderStrings of(BuildContext context) => Localizations.localeOf(context).languageCode == 'en'
      ? const EnglishTableOrderStrings()
      : const FrenchTableOrderStrings();

  String get languageCode;
  String table(int number);
  String status(TableOrderStatus status);
  String get unanswered;
  String payment(TablePayment payment, {required bool paid});
  String orderAt(String time);
  String get paid;
  String get stillDue;
  String get refunded;
}
