import 'personal_info_step.dart';
import 'waiting_approval_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../../core/network/api_error_localizer.dart';
import '../../../../home/presentation/screens/home_screen.dart';
import '../../providers/rider_onboarding_provider.dart';

class OtpVerifyStep extends ConsumerStatefulWidget {
  const OtpVerifyStep({
    super.key,
    required this.phoneNumber,
    
  });

  final String phoneNumber;
  

  @override
  ConsumerState<OtpVerifyStep> createState() => _OtpVerifyStepState();
}

class _OtpVerifyStepState extends ConsumerState<OtpVerifyStep> {
  final _otpController = AmansiOtpInputController();

  String get _maskedPhone {
    final p = widget.phoneNumber;
    if (p.length >= 8) {
      final start = p.substring(0, p.length - 7);
      final end = p.substring(p.length - 2);
      return '$start•••••$end';
    }
    return p;
  }

  Future<void> _handleCompleted(String code) async {
    await ref.read(riderOnboardingProvider.notifier).verifyOtp(
      widget.phoneNumber,
      code,
    );
  }

  Future<void> _handleResend() async {
    await ref.read(riderOnboardingProvider.notifier).requestOtp(widget.phoneNumber);
    _otpController.clear();
    ref.read(riderOnboardingProvider.notifier).clearSuccess();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (next.successEvent == 'verifyOtp') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();
        
        if (next.hasAccessToken) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        } else if (next.onboardingCompleted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const WaitingApprovalStep()),
            (route) => false,
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const PersonalInfoStep(),
            ),
          );
        }
      }
    });

    final authState = ref.watch(riderOnboardingProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                l10n.otpTitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w400,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.otpSentTo(_maskedPhone),
                style: const TextStyle(color: AmansiColors.textMuted),
              ),
              const SizedBox(height: 56.0),
              AmansiOtpInput(
                controller: _otpController,
                length: 4,
                errorText: authState.error != null ? localizeApiError(
                  context, 
                  authState.error!,
                  invalidCredentialsMessage: l10n.otpIncorrect,
                ) : null,
                onCompleted: authState.isLoading ? (_) {} : _handleCompleted,
              ),
              const SizedBox(height: AmansiSpacing.l),
              SizedBox(
                height: 24.0,
                child: authState.isLoading ? const Center(child: CircularProgressIndicator()) : null,
              ),
              Center(
                child: AmansiCountdownLink(
                  label: l10n.resendCode,
                  duration: const Duration(seconds: 60),
                  countdownLabelBuilder:
                      (seconds) => l10n.resendCodeCountdown(seconds),
                  onPressed: authState.isLoading ? null : _handleResend,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
