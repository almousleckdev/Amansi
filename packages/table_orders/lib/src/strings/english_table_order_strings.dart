import '../table_order_status.dart';
import '../table_payment.dart';
import 'table_order_strings.dart';

class EnglishTableOrderStrings extends TableOrderStrings {
  const EnglishTableOrderStrings();

  @override
  String get languageCode => 'en';

  @override
  String table(int number) => 'Table $number';

  @override
  String status(TableOrderStatus status) => switch (status) {
    TableOrderStatus.pendingPayment => 'To pay',
    TableOrderStatus.placed => 'Sent',
    TableOrderStatus.accepted => 'Accepted',
    TableOrderStatus.preparing => 'In the kitchen',
    TableOrderStatus.served => 'Served',
    TableOrderStatus.rejected => 'Declined',
    TableOrderStatus.cancelled => 'Cancelled',
  };

  @override
  String get unanswered => 'No answer';

  @override
  String payment(TablePayment payment, {required bool paid}) => switch ((payment, paid)) {
    (TablePayment.app, true) => 'Paid',
    (TablePayment.app, false) => 'To pay',
    (TablePayment.cash, true) => 'Paid in cash',
    (TablePayment.cash, false) => 'Cash',
  };

  @override
  String orderAt(String time) => 'Order of $time';

  @override
  String get paid => 'Already paid';

  @override
  String get stillDue => 'Still to pay';

  @override
  String get refunded => 'The payment is refunded in full.';
}
