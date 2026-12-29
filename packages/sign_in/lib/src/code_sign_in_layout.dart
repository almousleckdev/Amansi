import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import 'strings/sign_in_strings.dart';

class CodeSignInLayout extends StatelessWidget {
  const CodeSignInLayout({
    super.key,
    required this.phoneNumber,
    required this.controller,
    required this.onCode,
    required this.onResend,
    this.busy = false,
  });

  static const _codeLength = 4;
  static const _resendDelay = Duration(seconds: 60);

  final String phoneNumber;
  final AmansiOtpInputController controller;
  final ValueChanged<String> onCode;
  final VoidCallback onResend;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.of(context);
    return AmansiAuthLayout(
      title: strings.codeTitle,
      description: strings.codeSentTo('$maliCountryCode ${maskedLocalDigits(phoneNumber)}'),
      children: [
        AmansiOtpInput(controller: controller, length: _codeLength, onCompleted: busy ? (_) {} : onCode),
        const SizedBox(height: AmansiSpacing.l),
        SizedBox(height: 24, child: busy ? const Center(child: CircularProgressIndicator.adaptive()) : null),
        Center(
          child: AmansiCountdownLink(
            label: strings.resendCode,
            duration: _resendDelay,
            countdownLabelBuilder: strings.resendCodeIn,
            onPressed: busy ? null : onResend,
          ),
        ),
      ],
    );
  }
}
