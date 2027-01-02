import '../table_call_reason.dart';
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

  @override
  String get atThisTable => 'À cette table';

  @override
  String get you => 'Vous';

  @override
  String get guest => 'Un invité';

  @override
  String get hasLeft => 'A quitté la table';

  @override
  String get paidLabel => 'Payé';

  @override
  String get waitsToPayCash => 'Attend le serveur pour payer';

  @override
  String get accept => 'Accepter';

  @override
  String get refuse => 'Refuser';

  @override
  String dishes(int count) => switch (count) {
    0 => 'Aucun plat',
    1 => '1 plat',
    _ => '$count plats',
  };

  @override
  String wantsToJoin(String name) => '$name veut rejoindre la table';

  @override
  String callReason(TableCallReason reason) => switch (reason) {
    TableCallReason.question => 'Une question',
    TableCallReason.waterOrCutlery => "De l'eau ou des couverts",
    TableCallReason.problemWithADish => 'Un problème avec un plat',
    TableCallReason.other => 'Autre chose',
  };
}
