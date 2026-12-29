import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/rider_onboarding_provider.dart';
import '../rider_application_screen.dart';

class SignUpStep extends ConsumerWidget {
  const SignUpStep({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final token = ref.watch(riderOnboardingProvider.select((state) => state.onboardingToken));
    if (token == null) return const SizedBox.shrink();
    return RiderApplicationScreen(token: token, phoneNumber: phoneNumber);
  }
}
