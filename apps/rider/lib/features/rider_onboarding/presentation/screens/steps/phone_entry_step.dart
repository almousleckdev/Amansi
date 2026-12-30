import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/providers/app_links_provider.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';
import '../../widgets/show_onboarding_error.dart';
import 'otp_verify_step.dart';
import 'password_login_step.dart';

class PhoneEntryStep extends ConsumerStatefulWidget {
  const PhoneEntryStep({super.key});

  @override
  ConsumerState<PhoneEntryStep> createState() => _PhoneEntryStepState();
}

class _PhoneEntryStepState extends ConsumerState<PhoneEntryStep> {
  final _consent = SignInConsentController();
  String _phoneNumber = '';

  @override
  void dispose() {
    _consent.dispose();
    super.dispose();
  }

  Future<void> _sendCode(String phoneNumber) async {
    _phoneNumber = phoneNumber;
    await ref.read(riderOnboardingProvider.notifier).requestOtp(phoneNumber);
  }

  void _usePassword() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PasswordLoginStep()));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (showOnboardingError(context, ref, next)) return;
      if (next.successEvent == 'requestOtp' && (ModalRoute.of(context)?.isCurrent ?? false)) {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => OtpVerifyStep(phoneNumber: _phoneNumber)));
      }
    });

    final authState = ref.watch(riderOnboardingProvider);
    final l10n = AppLocalizations.of(context);

    return PhoneSignInLayout(
      title: l10n.authWelcomeTitle,
      description: l10n.phoneAutoCreateHint,
      consent: _consent,
      onOpenPage: (path) => ref.read(appLinksProvider).openPage(context, path),
      busy: authState.isLoading,
      sending: authState.isLoading,
      onSendCode: _sendCode,
      onUsePassword: _usePassword,
      onHelp: () => ref.read(appLinksProvider).openHelp(context),
    );
  }
}
