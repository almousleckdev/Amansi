import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../../core/network/api_error_localizer.dart';
import '../../../../../app/session_gate.dart';
import '../../../../../core/session/session_controller.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';
import '../../widgets/legal_consent_row.dart';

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
    await ref
        .read(riderOnboardingProvider.notifier)
        .loginWithPassword(phone, _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (next.successEvent == 'loginWithPassword') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();
        
        if (next.hasAccessToken) {
          ref.read(sessionProvider.notifier).signIn();
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => const SessionGate()),
            (route) => false,
          );
        } else if (next.onboardingToken != null) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const WaitingApprovalStep()),
            (route) => false,
          );
        }
      }
    });

    final authState = ref.watch(riderOnboardingProvider);
    final l10n = AppLocalizations.of(context);

    final canSubmit = !authState.isLoading &&
        _phoneController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(
            physics: const ClampingScrollPhysics(),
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
                        ],
                      ),
                      const SizedBox(height: 60),
                      Text(
                        l10n.passwordLoginTitle,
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
                      ),
                      const SizedBox(height: 16),

                      PasswordField(
                        controller: _passwordController,
                        placeholder: l10n.passwordHint,
                        errorText: authState.error != null
                            ? localizeApiError(context, authState.error!)
                            : null,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => canSubmit ? _handleLogin() : null,
                      ),

                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () {
                          showAmansiMessage(context, l10n.troubleLink);
                        },
                        child: Text(
                          l10n.troubleLink,
                          style: const TextStyle(
                            color: AmansiColors.primary,
                            fontSize: 13,
                          ),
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
                          label: l10n.loginButton,
                          loading: authState.isLoading,
                          onPressed: canSubmit ? _handleLogin : null,
                        ),
                      ),

                      const Spacer(),
                      const SizedBox(height: 40),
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
