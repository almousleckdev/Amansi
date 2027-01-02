import 'package:flutter/widgets.dart';

import '../table_call_reason.dart';
import '../table_order_status.dart';
import '../table_payment.dart';
import '../table_person.dart';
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

  String get atThisTable;

  String get you;

  String get guest;

  String get hasLeft;

  String get paidLabel;

  String get waitsToPayCash;

  String get accept;

  String get refuse;

  String dishes(int count);

  String wantsToJoin(String name);

  String callReason(TableCallReason reason);

  String nameOf(TablePerson person) => person.isMe ? you : person.name ?? guest;
}
