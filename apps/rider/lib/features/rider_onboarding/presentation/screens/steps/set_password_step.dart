import 'waiting_approval_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../../core/network/api_error_localizer.dart';
import '../../providers/rider_onboarding_provider.dart';

class SetPasswordStep extends ConsumerStatefulWidget {
  const SetPasswordStep({super.key});
  
  

  @override
  ConsumerState<SetPasswordStep> createState() => _SetPasswordStepState();
}

class _SetPasswordStepState extends ConsumerState<SetPasswordStep> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _terms = false;
  bool _privacy = false;
  bool _codeOfConduct = false;
  bool _goodStanding = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
    _confirmController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    await ref.read(riderOnboardingProvider.notifier).setPasswordAndSubmit(
      _passwordController.text,
      terms: _terms,
      privacy: _privacy,
      codeOfConduct: _codeOfConduct,
      goodStanding: _goodStanding,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (next.successEvent == 'setPasswordAndSubmit') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();
        
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const WaitingApprovalStep(),
          ),
          (route) => false,
        );

      }
    });

    final authState = ref.watch(riderOnboardingProvider);
    final l10n = AppLocalizations.of(context);
    
    bool canSubmit = !authState.isLoading && 
      _passwordController.text.isNotEmpty && 
      _confirmController.text.isNotEmpty &&
      _passwordController.text == _confirmController.text &&
      _passwordController.text.length >= 8 &&
      _terms && _privacy && _codeOfConduct && _goodStanding;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      const Text(
                        'Create Password',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'This password will be used to log into your driver account.',
                        style: TextStyle(color: AmansiColors.textMuted),
                      ),
                      const SizedBox(height: 32),
                      
                      if (authState.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Text(
                            localizeApiError(context, authState.error!),
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),

                      PasswordField(
                        controller: _passwordController,
                        placeholder: l10n.passwordHint,
                      ),
                      const SizedBox(height: 16),
                      PasswordField(
                        controller: _confirmController,
                        placeholder: 'Confirm Password',
                        errorText: (_passwordController.text.isNotEmpty && _confirmController.text.isNotEmpty && _passwordController.text != _confirmController.text) ? 'Passwords do not match' : null,
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Agreements & Consents',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AmansiConsentCheckbox(
                        value: _terms,
                        onChanged: (v) => setState(() => _terms = v ?? false),
                        label: const TextSpan(text: 'I agree to the Terms of Service'),
                      ),
                      AmansiConsentCheckbox(
                        value: _privacy,
                        onChanged: (v) => setState(() => _privacy = v ?? false),
                        label: const TextSpan(text: 'I agree to the Privacy Policy'),
                      ),
                      AmansiConsentCheckbox(
                        value: _codeOfConduct,
                        onChanged: (v) => setState(() => _codeOfConduct = v ?? false),
                        label: const TextSpan(text: 'I agree to the Code of Conduct'),
                      ),
                      AmansiConsentCheckbox(
                        value: _goodStanding,
                        onChanged: (v) => setState(() => _goodStanding = v ?? false),
                        label: const TextSpan(text: 'I declare that I am in good standing'),
                      ),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  child: AmansiButton(
                    label: 'Submit Registration',
                    loading: authState.isLoading,
                    onPressed: canSubmit ? _handleSubmit : null,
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
