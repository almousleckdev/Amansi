import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'rider_onboarding_state.dart';
import 'rider_onboarding_notifier.dart';

final riderOnboardingProvider = NotifierProvider.autoDispose<RiderOnboardingNotifier, RiderOnboardingState>(
  RiderOnboardingNotifier.new,
);
