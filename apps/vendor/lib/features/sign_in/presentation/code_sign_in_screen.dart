import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_action_runner.dart';
import '../../../core/providers/network_providers.dart';
import 'complete_sign_in.dart';

class CodeSignInScreen extends ConsumerStatefulWidget {
  const CodeSignInScreen({super.key, required this.phoneNumber, this.registering = false});

  final String phoneNumber;
  final bool registering;

  @override
  ConsumerState<CodeSignInScreen> createState() => _CodeSignInScreenState();
}

class _CodeSignInScreenState extends ConsumerState<CodeSignInScreen> with ApiActionRunner {
  final _code = AmansiOtpInputController();

  Future<void> _verify(String code) async {
    final verified = await run(() async {
      final answer = await ref.read(vendorAuthRepositoryProvider).verifyCode(widget.phoneNumber, code);
      if (!mounted) return;
      await completeSignIn(context, ref, answer, phoneNumber: widget.phoneNumber, registering: widget.registering);
    }, invalidCredentialsMessage: SignInStrings.of(context).codeIncorrect);
    if (!verified && mounted) _code.clear();
  }

  Future<void> _resend() async {
    await run(() => ref.read(vendorAuthRepositoryProvider).requestCode(widget.phoneNumber));
    if (mounted) _code.clear();
  }

  @override
  Widget build(BuildContext context) => CodeSignInLayout(
    phoneNumber: widget.phoneNumber,
    controller: _code,
    busy: busy,
    onCode: _verify,
    onResend: _resend,
  );
}
