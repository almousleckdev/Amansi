import 'sign_up_step.dart';
import 'waiting_approval_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/generated/app_localizations.dart';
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

  String get _maskedPhone => '$maliCountryCode ${maskedLocalDigits(widget.phoneNumber)}';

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
    final l10n = AppLocalizations.of(context);
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (next.error != null) _otpController.clear();
      if (showOnboardingError(context, ref, next, invalidCredentialsMessage: l10n.otpIncorrect)) return;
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

    return AmansiAuthLayout(
      title: l10n.otpTitle,
      description: l10n.otpSentTo(_maskedPhone),
      children: [
        AmansiOtpInput(
          controller: _otpController,
          length: 4,
          onCompleted: authState.isLoading ? (_) {} : _handleCompleted,
        ),
        const SizedBox(height: AmansiSpacing.l),
        SizedBox(
          height: 24,
          child: authState.isLoading ? const Center(child: CircularProgressIndicator.adaptive()) : null,
        ),
        Center(
          child: AmansiCountdownLink(
            label: l10n.resendCode,
            duration: const Duration(seconds: 60),
            countdownLabelBuilder: (seconds) => l10n.resendCodeCountdown(seconds),
            onPressed: authState.isLoading ? null : _handleResend,
          ),
        ),
      ],
    );
  }
}
