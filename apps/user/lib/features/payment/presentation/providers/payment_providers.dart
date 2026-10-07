import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/card_payment_launcher.dart';
import '../../data/stripe_card_payment_launcher.dart';

final cardPaymentLauncherProvider = Provider<CardPaymentLauncher>((ref) => const StripeCardPaymentLauncher());
