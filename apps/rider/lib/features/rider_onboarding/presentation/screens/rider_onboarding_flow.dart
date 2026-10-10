import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'steps/phone_entry_step.dart';

class RiderOnboardingFlow extends ConsumerWidget {
  const RiderOnboardingFlow({super.key, required this.onApproved});

  final VoidCallback onApproved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const PhoneEntryStep();
  }
}
