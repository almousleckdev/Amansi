import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../../app/session_gate.dart';
import '../../../../../core/session/session_controller.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';
import '../../widgets/show_onboarding_error.dart';
import '../../widgets/show_trouble_sheet.dart';
import '../../widgets/legal_consent_row.dart';

import 'sign_up_step.dart';
import 'waiting_approval_step.dart';

class PasswordLoginStep extends ConsumerStatefulWidget {
  const PasswordLoginStep({super.key});

  @override
  ConsumerState<PasswordLoginStep> createState() => _PasswordLoginStepState();
}

class _PasswordLoginStepState extends ConsumerState<PasswordLoginStep> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _consentAccepted = false;
  final _consentController = AmansiConsentCheckboxController();

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _consentController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_consentAccepted) {
      _consentController.promptForConsent();
      return;
    }
    final phone = toE164(_phoneController.text.trim());
    await ref.read(riderOnboardingProvider.notifier).loginWithPassword(phone, _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (showOnboardingError(context, ref, next, invalidCredentialsMessage: l10n.incorrectPhoneOrPassword)) return;
      if (next.successEvent == 'loginWithPassword') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();

        if (next.hasAccessToken) {
          ref.read(sessionProvider.notifier).signIn();
          Navigator.of(
            context,
          ).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const SessionGate()), (route) => false);
        } else if (next.onboardingToken != null && !next.onboardingCompleted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => SignUpStep(phoneNumber: toE164(_phoneController.text.trim()))),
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
    final canSubmit =
        !authState.isLoading &&
        isValidMaliPhoneDigits(_phoneController.text.trim()) &&
        _passwordController.text.isNotEmpty;

    return AmansiAuthLayout(
      title: l10n.passwordLoginTitle,
      children: [
        PhoneNumberField(controller: _phoneController, placeholder: l10n.phoneNumberHint),
        const SizedBox(height: AmansiSpacing.m),
        PasswordField(
          controller: _passwordController,
          placeholder: l10n.passwordHint,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => canSubmit ? _handleLogin() : null,
        ),
        const SizedBox(height: AmansiSpacing.l),
        LegalConsentRow(
          value: _consentAccepted,
          controller: _consentController,
          onChanged: (value) => setState(() => _consentAccepted = value),
        ),
        const SizedBox(height: AmansiSpacing.m),
        AmansiButton(label: l10n.loginButton, loading: authState.isLoading, onPressed: canSubmit ? _handleLogin : null),
        const SizedBox(height: AmansiSpacing.s),
        Align(
          alignment: Alignment.centerRight,
          child: AmansiTextButton(
            fontSize: 14,
            label: l10n.troubleLink,
            onPressed: () => showTroubleSheet(context, onUseCode: () => Navigator.of(context).maybePop()),
          ),
        ),
      ],
    );
  }
}
