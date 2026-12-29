import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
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

    final strings = SignInStrings.of(context);
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.successEvent == 'requestOtp' || next.successEvent == 'requestLinkPhoneOtp') {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        return;
      }
      if (next.error != null) _otpController.clear();
      followAuthState(context, ref, next, invalidCredentialsMessage: strings.codeIncorrect);
    });

    return CodeSignInLayout(
      phoneNumber: widget.phoneNumber,
      controller: _otpController,
      busy: authState.isLoading,
      onCode: _handleCompleted,
      onResend: _handleResend,
    );
  }
}
