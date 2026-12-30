import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/generated/app_localizations.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';
import '../../widgets/show_onboarding_error.dart';
import 'waiting_approval_step.dart';

class SetPasswordStep extends ConsumerStatefulWidget {
  const SetPasswordStep({super.key});

  @override
  ConsumerState<SetPasswordStep> createState() => _SetPasswordStepState();
}

class _SetPasswordStepState extends ConsumerState<SetPasswordStep> {
  bool _terms = false;
  bool _privacy = false;
  bool _codeOfConduct = false;
  bool _goodStanding = false;

  Future<void> _submit(String password) => ref
      .read(riderOnboardingProvider.notifier)
      .setPasswordAndSubmit(
        password,
        terms: _terms,
        privacy: _privacy,
        codeOfConduct: _codeOfConduct,
        goodStanding: _goodStanding,
      );

  Widget _agreement(String text, bool value, ValueChanged<bool> onChanged) => AmansiConsentCheckbox(
    value: value,
    onChanged: (accepted) => setState(() => onChanged(accepted ?? false)),
    label: TextSpan(text: text),
  );

  @override
  Widget build(BuildContext context) {
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (showOnboardingError(context, ref, next)) return;
      if (next.successEvent == 'setPasswordAndSubmit') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();
        Navigator.of(
          context,
        ).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const WaitingApprovalStep()), (route) => false);
      }
    });
    final l10n = AppLocalizations.of(context);
    return NewPasswordLayout(
      title: l10n.onbCreatePassword,
      description: l10n.onbPasswordIntro,
      saveLabel: l10n.onbSubmit,
      saving: ref.watch(riderOnboardingProvider).isLoading,
      onSave: (_, password) => _submit(password),
      agreed: _terms && _privacy && _codeOfConduct && _goodStanding,
      agreements: [
        Text(l10n.onbConsentsTitle, style: const TextStyle(fontSize: 14, color: AmansiColors.textPrimary)),
        const SizedBox(height: AmansiSpacing.m),
        _agreement(l10n.onbAgreeTerms, _terms, (value) => _terms = value),
        _agreement(l10n.onbAgreePrivacy, _privacy, (value) => _privacy = value),
        _agreement(l10n.onbAgreeConduct, _codeOfConduct, (value) => _codeOfConduct = value),
        _agreement(l10n.onbAgreeStanding, _goodStanding, (value) => _goodStanding = value),
      ],
    );
  }
}
