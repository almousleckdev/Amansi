import 'card_payment_outcome.dart';

class CardPaymentResult {
  const CardPaymentResult(this.outcome, {this.failureMessage});

  final CardPaymentOutcome outcome;
  final String? failureMessage;
}
