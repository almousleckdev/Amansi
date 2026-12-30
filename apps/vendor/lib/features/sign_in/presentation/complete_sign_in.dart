import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/session/session_controller.dart';
import '../../registration/presentation/restaurant_application_screen.dart';
import '../data/vendor_sign_in.dart';
import 'not_registered_screen.dart';

Future<void> completeSignIn(
  BuildContext context,
  WidgetRef ref,
  VendorSignIn answer, {
  required String phoneNumber,
  bool registering = false,
}) async {
  final navigator = Navigator.of(context);
  if (answer.onboardingToken case final onboardingToken?) {
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => registering
            ? RestaurantApplicationScreen(phoneNumber: phoneNumber, onboardingToken: onboardingToken)
            : NotRegisteredScreen(phoneNumber: phoneNumber, onboardingToken: onboardingToken),
      ),
      (route) => route.isFirst,
    );
    return;
  }
  await ref.read(sessionProvider.notifier).signIn(answer.tokens!);
  if (navigator.mounted) navigator.popUntil((route) => route.isFirst);
}
