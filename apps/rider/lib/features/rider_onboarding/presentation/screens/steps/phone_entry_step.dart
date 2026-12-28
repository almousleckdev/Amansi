import 'otp_verify_step.dart';
import 'password_login_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/generated/app_localizations.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';
import '../../widgets/show_onboarding_error.dart';
import '../../widgets/show_trouble_sheet.dart';
import '../../widgets/legal_consent_row.dart';

class PhoneEntryStep extends ConsumerStatefulWidget {
  const PhoneEntryStep({super.key});

  @override
  ConsumerState<PhoneEntryStep> createState() => _PhoneEntryStepState();
}

class _PhoneEntryStepState extends ConsumerState<PhoneEntryStep> {
  final _phoneController = TextEditingController();
  final _consentController = AmansiConsentCheckboxController();
  bool _consentAccepted = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _consentController.dispose();
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    final localDigits = _phoneController.text.trim();
    if (!isValidMaliPhoneDigits(localDigits)) {
      showAmansiMessage(context, AppLocalizations.of(context).invalidPhoneNumber, tone: AmansiMessageTone.warning);
      return;
    }
    if (!_consentAccepted) {
      _consentController.promptForConsent();
      return;
    }

    final phoneNumber = toE164(localDigits);
    await ref.read(riderOnboardingProvider.notifier).requestOtp(phoneNumber);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (showOnboardingError(context, ref, next)) return;
      if (next.successEvent == 'requestOtp' && (ModalRoute.of(context)?.isCurrent ?? false)) {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => OtpVerifyStep(phoneNumber: toE164(_phoneController.text.trim()))));
      }
    });

    final authState = ref.watch(riderOnboardingProvider);
    final l10n = AppLocalizations.of(context);
    final canSubmit = !authState.isLoading && isValidMaliPhoneDigits(_phoneController.text.trim());

    return AmansiAuthLayout(
      title: l10n.authWelcomeTitle,
      description: l10n.phoneAutoCreateHint,
      children: [
        PhoneNumberField(
          controller: _phoneController,
          placeholder: l10n.phoneNumberHint,
          onSubmitted: (_) => _handleSendCode(),
        ),
        const SizedBox(height: AmansiSpacing.l),
        LegalConsentRow(
          value: _consentAccepted,
          controller: _consentController,
          onChanged: (value) => setState(() => _consentAccepted = value),
        ),
        const SizedBox(height: AmansiSpacing.m),
        AmansiButton(
          label: l10n.sendCodeButton,
          loading: authState.isLoading,
          onPressed: canSubmit ? _handleSendCode : null,
        ),
        const SizedBox(height: AmansiSpacing.s),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: AmansiTextButton(
                fontSize: 14,
                label: l10n.passwordLoginLink,
                onPressed: authState.isLoading
                    ? null
                    : () => Navigator.of(
                        context,
                      ).push(MaterialPageRoute<void>(builder: (_) => const PasswordLoginStep())),
              ),
            ),
            AmansiTextButton(fontSize: 14, label: l10n.troubleLink, onPressed: () => showTroubleSheet(context)),
          ],
        ),
      ],
    );
  }
}
