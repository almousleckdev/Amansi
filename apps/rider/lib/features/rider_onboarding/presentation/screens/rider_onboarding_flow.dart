import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'steps/phone_entry_step.dart';

class RiderOnboardingFlow extends ConsumerWidget {
  const RiderOnboardingFlow({super.key, required this.onApproved});
  
  final VoidCallback onApproved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We start at PhoneEntryStep, the rest of the flow is pushed onto the Navigator.
    // When approved, we'll need a way to call onApproved. We can pass it or use a provider.
    // For now, let's just render PhoneEntryStep. 
    // Ideally we should check if they have a token and resume!
    // But since this is a clean start, PhoneEntry is fine.
    return const PhoneEntryStep();
  }
}
