import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'sign_in_consent_controller.dart';
import 'strings/sign_in_strings.dart';

class LegalConsentRow extends StatefulWidget {
  const LegalConsentRow({super.key, required this.consent, required this.onOpenPage});

  final SignInConsentController consent;
  final ValueChanged<String> onOpenPage;

  @override
  State<LegalConsentRow> createState() => _LegalConsentRowState();
}

class _LegalConsentRowState extends State<LegalConsentRow> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()..onTap = () => widget.onOpenPage('/legal/terms');
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()..onTap = () => widget.onOpenPage('/legal/privacy');

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.of(context);
    const linkStyle = TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w600, fontSize: 13);
    return ListenableBuilder(
      listenable: widget.consent,
      builder: (context, _) => AmansiConsentCheckbox(
        value: widget.consent.accepted,
        onChanged: (value) => widget.consent.accepted = value ?? false,
        controller: widget.consent.checkbox,
        promptMessage: strings.consentRequired,
        label: TextSpan(
          style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4),
          children: [
            TextSpan(text: strings.consentStart),
            TextSpan(text: strings.terms, style: linkStyle, recognizer: _terms),
            TextSpan(text: strings.consentMiddle),
            TextSpan(text: strings.privacy, style: linkStyle, recognizer: _privacy),
            TextSpan(text: strings.consentEnd),
          ],
        ),
      ),
    );
  }
}
