import 'otp_verify_step.dart';
import 'password_login_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../../core/network/api_error_localizer.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';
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
    if (!_consentAccepted) {
      _consentController.promptForConsent();
      return;
    }

    final localDigits = _phoneController.text.trim();
    if (localDigits.isEmpty) return;

    final phoneNumber = toE164(localDigits);
    await ref.read(riderOnboardingProvider.notifier).requestOtp(phoneNumber);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (next.successEvent == 'requestOtp' && (ModalRoute.of(context)?.isCurrent ?? false)) {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OtpVerifyStep(
              phoneNumber: toE164(_phoneController.text.trim()),
            ),
          ),
        );
      }
    });

    final authState = ref.watch(riderOnboardingProvider);
    final l10n = AppLocalizations.of(context);
    final hasPhone = _phoneController.text.trim().isNotEmpty;
    final canSubmit = !authState.isLoading && hasPhone;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).canPop()
                                ? Navigator.of(context).pop()
                                : null,
                            child: const AmansiIcon(AmansiIcons.close,
                              color: AmansiColors.primary,
                              size: 32,
                            ),
                          ),
                          const SizedBox(),
                        ],
                      ),
                      const SizedBox(height: 60),

                      Text(
                        l10n.authWelcomeTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 60),

                      PhoneNumberField(
                        controller: _phoneController,
                        placeholder: l10n.phoneNumberHint,
                        errorText: authState.error != null
                            ? localizeApiError(context, authState.error!)
                            : null,
                        autofocus: true,
                        onSubmitted: (_) => _handleSendCode(),
                      ),

                      const SizedBox(height: 16),
                      Text(
                        l10n.phoneAutoCreateHint,
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 48),
                      LegalConsentRow(
                        value: _consentAccepted,
                        controller: _consentController,
                        onChanged: (value) =>
                            setState(() => _consentAccepted = value),
                      ),

                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: AmansiButton(
                          label: l10n.sendCodeButton,
                          loading: authState.isLoading,
                          onPressed: canSubmit ? _handleSendCode : null,
                        ),
                      ),

                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: GestureDetector(
                              onTap: !authState.isLoading
                                  ? () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const PasswordLoginStep(),
                                        ),
                                      )
                                  : null,
                              child: Text(
                                l10n.passwordLoginLink,
                                style: const TextStyle(
                                  color: AmansiColors.primary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Flexible(
                            child: GestureDetector(
                              onTap: () {
                                showAmansiMessage(context, l10n.troubleLink);
                              },
                              child: Text(
                                l10n.troubleLink,
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  color: AmansiColors.primary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 48),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
