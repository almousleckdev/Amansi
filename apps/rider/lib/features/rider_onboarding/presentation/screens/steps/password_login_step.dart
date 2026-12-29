import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/session_gate.dart';
import '../../../../../core/session/session_controller.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';
import '../../widgets/show_onboarding_error.dart';
import '../../../../../core/platform/open_website_page.dart';
import '../../widgets/open_sign_in_help.dart';

import 'sign_up_step.dart';
import 'waiting_approval_step.dart';

class PasswordLoginStep extends ConsumerStatefulWidget {
  const PasswordLoginStep({super.key});

  @override
  ConsumerState<PasswordLoginStep> createState() => _PasswordLoginStepState();
}

class _PasswordLoginStepState extends ConsumerState<PasswordLoginStep> {
  final _consent = SignInConsentController();
  String _phoneNumber = '';

  @override
  void dispose() {
    _consent.dispose();
    super.dispose();
  }

  Future<void> _signIn(String phoneNumber, String password) async {
    _phoneNumber = phoneNumber;
    await ref.read(riderOnboardingProvider.notifier).loginWithPassword(phoneNumber, password);
  }

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.of(context);
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (showOnboardingError(context, ref, next, invalidCredentialsMessage: strings.phoneOrPasswordIncorrect)) return;
      if (next.successEvent == 'loginWithPassword') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();

        if (next.hasAccessToken) {
          ref.read(sessionProvider.notifier).signIn();
          Navigator.of(
            context,
          ).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const SessionGate()), (route) => false);
        } else if (next.onboardingToken != null && !next.onboardingCompleted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => SignUpStep(phoneNumber: _phoneNumber)),
            (route) => route.isFirst,
          );
        } else if (next.onboardingToken != null) {
          Navigator.of(
            context,
          ).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WaitingApprovalStep()), (route) => false);
        }
      }
    });

    final authState = ref.watch(riderOnboardingProvider);

    return PasswordSignInLayout(
      consent: _consent,
      onOpenPage: (path) => openWebsitePage(context, ref, path),
      busy: authState.isLoading,
      sending: authState.isLoading,
      onSignIn: _signIn,
      onHelp: () => openSignInHelp(context, ref, onUseCode: () => Navigator.of(context).maybePop()),
    );
  }
}
