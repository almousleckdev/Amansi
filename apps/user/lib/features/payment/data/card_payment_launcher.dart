import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

enum CardPaymentOutcome { succeeded, cancelled, failed }

class CardPaymentResult {
  const CardPaymentResult(this.outcome, {this.failureMessage});

  final CardPaymentOutcome outcome;
  final String? failureMessage;
}

abstract interface class CardPaymentLauncher {
  Future<CardPaymentResult> pay({
    required String publishableKey,
    required String clientSecret,
    required String merchantName,
  });
}

class StripeCardPaymentLauncher implements CardPaymentLauncher {
  const StripeCardPaymentLauncher();

  @override
  Future<CardPaymentResult> pay({
    required String publishableKey,
    required String clientSecret,
    required String merchantName,
  }) async {
    try {
      Stripe.publishableKey = publishableKey;
      await Stripe.instance.applySettings();
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: merchantName,
          style: ThemeMode.light,
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(primary: AmansiColors.primary),
          ),
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return const CardPaymentResult(CardPaymentOutcome.succeeded);
    } on StripeException catch (error) {
      if (error.error.code == FailureCode.Canceled) {
        return const CardPaymentResult(CardPaymentOutcome.cancelled);
      }
      debugPrint('Stripe payment sheet failed: ${error.error.code} ${error.error.message}');
      return CardPaymentResult(CardPaymentOutcome.failed, failureMessage: error.error.localizedMessage ?? error.error.message);
    } on Object catch (error) {
      debugPrint('Card payment failed: $error');
      return CardPaymentResult(CardPaymentOutcome.failed, failureMessage: error.toString());
    }
  }
}
