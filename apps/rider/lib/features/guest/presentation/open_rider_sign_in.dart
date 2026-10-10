import 'package:flutter/material.dart';

import '../../rider_onboarding/presentation/screens/rider_onboarding_flow.dart';

void openRiderSignIn(BuildContext context) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => RiderOnboardingFlow(onApproved: () {})));
}
