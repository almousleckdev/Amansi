import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

enum CardPaymentOutcome { succeeded, cancelled, failed }

abstract interface class CardPaymentLauncher {
  Future<CardPaymentOutcome> pay({
    required String publishableKey,
    required String clientSecret,
    required String merchantName,
  });
}

class StripeCardPaymentLauncher implements CardPaymentLauncher {
  const StripeCardPaymentLauncher();

  @override
  Future<CardPaymentOutcome> pay({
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
      return CardPaymentOutcome.succeeded;
    } on StripeException catch (error) {
      return error.error.code == FailureCode.Canceled ? CardPaymentOutcome.cancelled : CardPaymentOutcome.failed;
    } on Object {
      return CardPaymentOutcome.failed;
    }
  }
}
