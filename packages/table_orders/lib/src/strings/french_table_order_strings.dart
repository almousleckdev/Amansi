import '../table_order_status.dart';
import '../table_payment.dart';
import 'table_order_strings.dart';

class FrenchTableOrderStrings extends TableOrderStrings {
  const FrenchTableOrderStrings();

  @override
  String get languageCode => 'fr';

  @override
  String table(int number) => 'Table $number';

  @override
  String status(TableOrderStatus status) => switch (status) {
    TableOrderStatus.pendingPayment => 'À payer',
    TableOrderStatus.placed => 'Envoyée',
    TableOrderStatus.accepted => 'Acceptée',
    TableOrderStatus.preparing => 'En cuisine',
    TableOrderStatus.served => 'Servie',
    TableOrderStatus.rejected => 'Refusée',
    TableOrderStatus.cancelled => 'Annulée',
  };

  @override
  String get unanswered => 'Sans réponse';

  @override
  String payment(TablePayment payment, {required bool paid}) => switch ((payment, paid)) {
    (TablePayment.app, true) => 'Payé',
    (TablePayment.app, false) => 'À payer',
    (TablePayment.cash, true) => 'Payé en espèces',
    (TablePayment.cash, false) => 'Espèces',
  };

  @override
  String orderAt(String time) => 'Commande de $time';

  @override
  String get paid => 'Déjà payé';

  @override
  String get stillDue => 'Reste à payer';

  @override
  String get refunded => 'Le paiement est remboursé en totalité.';
}
