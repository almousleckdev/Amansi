import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../app/app_shell.dart';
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
    if (widget.mode == OtpVerifyMode.linkAfterOAuth) {
      await ref.read(authNotifierProvider.notifier).completePhoneLink(
        widget.phoneNumber,
        code,
        widget.verificationToken!,
      );
    } else {
      await ref.read(authNotifierProvider.notifier).verifyOtpAndLogin(
        widget.phoneNumber,
        code,
        initialPassword: widget.initialPassword,
      );
    }
  }

  Future<void> _handleResend() async {
    if (widget.mode == OtpVerifyMode.linkAfterOAuth) {
      await ref.read(authNotifierProvider.notifier).requestLinkPhoneOtp(
        widget.phoneNumber,
        widget.verificationToken!,
      );
    } else {
      await ref.read(authNotifierProvider.notifier).requestOtp(widget.phoneNumber);
    }
    _otpController.clear();
    ref.read(authNotifierProvider.notifier).clearSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.successEvent == 'verifyOtpAndLogin' || next.successEvent == 'completePhoneLink') {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const AppShell()),
          (route) => false,
        );
      } else if (next.successEvent == 'requestOtp' || next.successEvent == 'requestLinkPhoneOtp') {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        
      }
      
      if (next.error != null && previous?.error != next.error) {
        _otpController.clear();
      }
    });

    final l10n = AppLocalizations.of(context);

    return AmansiScaffold(
      title: l10n.otpTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AmansiSpacing.l,
          vertical: AmansiSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
              child: authState.isLoading ? const Center(child: CircularProgressIndicator.adaptive()) : null,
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
    );
  }
}
