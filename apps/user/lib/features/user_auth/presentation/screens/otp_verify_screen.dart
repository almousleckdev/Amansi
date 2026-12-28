import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../guest/follow_auth_state.dart';
import 'otp_verify_mode.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  const OtpVerifyScreen({
    super.key,
    required this.phoneNumber,
    required this.mode,
    this.initialPassword,
    this.verificationToken,
  });

  final String phoneNumber;
  final OtpVerifyMode mode;
  final String? initialPassword;
  final String? verificationToken;

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _otpController = AmansiOtpInputController();

  String get _maskedPhone => '$maliCountryCode ${maskedLocalDigits(widget.phoneNumber)}';

  Future<void> _handleCompleted(String code) async {
    if (widget.mode == OtpVerifyMode.linkAfterOAuth) {
      await ref
          .read(authNotifierProvider.notifier)
          .completePhoneLink(widget.phoneNumber, code, widget.verificationToken!);
    } else {
      await ref
          .read(authNotifierProvider.notifier)
          .verifyOtpAndLogin(widget.phoneNumber, code, initialPassword: widget.initialPassword);
    }
  }

  Future<void> _handleResend() async {
    if (widget.mode == OtpVerifyMode.linkAfterOAuth) {
      await ref.read(authNotifierProvider.notifier).requestLinkPhoneOtp(widget.phoneNumber, widget.verificationToken!);
    } else {
      await ref.read(authNotifierProvider.notifier).requestOtp(widget.phoneNumber);
    }
    _otpController.clear();
    ref.read(authNotifierProvider.notifier).clearSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    final l10n = AppLocalizations.of(context);
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.successEvent == 'requestOtp' || next.successEvent == 'requestLinkPhoneOtp') {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        return;
      }
      if (next.error != null) _otpController.clear();
      followAuthState(context, ref, next, invalidCredentialsMessage: l10n.otpIncorrect);
    });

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
