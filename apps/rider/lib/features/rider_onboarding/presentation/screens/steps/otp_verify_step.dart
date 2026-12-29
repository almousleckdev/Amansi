import 'sign_up_step.dart';
import 'waiting_approval_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/session_gate.dart';
import '../../../../../core/session/session_controller.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';
import '../../widgets/show_onboarding_error.dart';

class OtpVerifyStep extends ConsumerStatefulWidget {
  const OtpVerifyStep({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  ConsumerState<OtpVerifyStep> createState() => _OtpVerifyStepState();
}

class _OtpVerifyStepState extends ConsumerState<OtpVerifyStep> {
  final _otpController = AmansiOtpInputController();

  Future<void> _handleCompleted(String code) async {
    await ref.read(riderOnboardingProvider.notifier).verifyOtp(widget.phoneNumber, code);
  }

  Future<void> _handleResend() async {
    await ref.read(riderOnboardingProvider.notifier).requestOtp(widget.phoneNumber);
    _otpController.clear();
    ref.read(riderOnboardingProvider.notifier).clearSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.of(context);
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (next.error != null) _otpController.clear();
      if (showOnboardingError(context, ref, next, invalidCredentialsMessage: strings.codeIncorrect)) return;
      if (next.successEvent == 'verifyOtp') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();

        if (next.hasAccessToken) {
          ref.read(sessionProvider.notifier).signIn();
          Navigator.of(
            context,
          ).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const SessionGate()), (route) => false);
        } else if (next.onboardingCompleted) {
          Navigator.of(
            context,
          ).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WaitingApprovalStep()), (route) => false);
        } else {
          Navigator.of(
            context,
          ).pushReplacement(MaterialPageRoute(builder: (_) => SignUpStep(phoneNumber: widget.phoneNumber)));
        }
      }
    });

    final authState = ref.watch(riderOnboardingProvider);

    return CodeSignInLayout(
      phoneNumber: widget.phoneNumber,
      controller: _otpController,
      busy: authState.isLoading,
      onCode: _handleCompleted,
      onResend: _handleResend,
    );
  }
}
