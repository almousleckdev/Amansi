import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../providers/rider_onboarding_provider.dart';
import '../providers/rider_onboarding_state.dart';

bool showOnboardingError(
  BuildContext context,
  WidgetRef ref,
  RiderOnboardingState state, {
  String? invalidCredentialsMessage,
}) {
  final error = state.error;
  if (error == null || !(ModalRoute.of(context)?.isCurrent ?? false)) return false;
  ref.read(riderOnboardingProvider.notifier).clearError();
  showAmansiMessage(
    context,
    localizeApiError(context, error, invalidCredentialsMessage: invalidCredentialsMessage),
    tone: AmansiMessageTone.error,
  );
  return true;
}
