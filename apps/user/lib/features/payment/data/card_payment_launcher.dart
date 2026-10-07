import 'card_payment_result.dart';

abstract interface class CardPaymentLauncher {
  Future<CardPaymentResult> pay({
    required String publishableKey,
    required String clientSecret,
    required String merchantName,
  });
}
