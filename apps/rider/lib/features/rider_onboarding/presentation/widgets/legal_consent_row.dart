import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/platform/open_website_page.dart';
import '../../../../../l10n/generated/app_localizations.dart';

class LegalConsentRow extends ConsumerStatefulWidget {
  const LegalConsentRow({super.key, required this.value, required this.onChanged, required this.controller});

  final bool value;
  final ValueChanged<bool> onChanged;
  final AmansiConsentCheckboxController controller;

  @override
  ConsumerState<LegalConsentRow> createState() => _LegalConsentRowState();
}

class _LegalConsentRowState extends ConsumerState<LegalConsentRow> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = () => _openLegal('terms');
    _privacyRecognizer = TapGestureRecognizer()..onTap = () => _openLegal('privacy');
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  Future<void> _openLegal(String document) => openWebsitePage(context, ref, '/legal/$document');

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
