import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../../l10n/generated/app_localizations.dart';

class LegalConsentRow extends StatefulWidget {
  const LegalConsentRow({
    super.key,
    required this.value,
    required this.onChanged,
    required this.controller,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final AmansiConsentCheckboxController controller;

  @override
  State<LegalConsentRow> createState() => _LegalConsentRowState();
}

class _LegalConsentRowState extends State<LegalConsentRow> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = () => _showComingSoon(AppLocalizations.of(context).termsOfService);
    _privacyRecognizer = TapGestureRecognizer()..onTap = () => _showComingSoon(AppLocalizations.of(context).privacyPolicy);
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  void _showComingSoon(String title) {
    showAdaptiveDialog<void>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(title),
        content: const Text('Coming soon'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const linkStyle = TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w600, fontSize: 13);
    return AmansiConsentCheckbox(
      value: widget.value,
      onChanged: (val) => widget.onChanged(val ?? false),
      controller: widget.controller,
      promptMessage: l10n.consentPromptMessage,
      label: TextSpan(
        style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4),
        children: [
          TextSpan(text: l10n.consentAgreementPrefix),
          TextSpan(text: l10n.termsOfService, style: linkStyle, recognizer: _termsRecognizer),
          TextSpan(text: l10n.consentAgreementMiddle),
          TextSpan(text: l10n.privacyPolicy, style: linkStyle, recognizer: _privacyRecognizer),
          TextSpan(text: l10n.consentAgreementSuffix),
        ],
      ),
    );
  }
}
