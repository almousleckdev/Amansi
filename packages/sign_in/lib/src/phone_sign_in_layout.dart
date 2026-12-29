import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import 'legal_consent_row.dart';
import 'sign_in_consent_controller.dart';
import 'strings/sign_in_strings.dart';

class PhoneSignInLayout extends StatefulWidget {
  const PhoneSignInLayout({
    super.key,
    required this.title,
    required this.onSendCode,
    required this.onHelp,
    this.description,
    this.onUsePassword,
    this.consent,
    this.onOpenPage,
    this.header,
    this.footer,
    this.busy = false,
    this.sending = false,
    this.autofocus = false,
  }) : assert(consent == null || onOpenPage != null);

  final String title;
  final String? description;
  final ValueChanged<String> onSendCode;
  final VoidCallback onHelp;
  final VoidCallback? onUsePassword;
  final SignInConsentController? consent;
  final ValueChanged<String>? onOpenPage;
  final Widget? header;
  final Widget? footer;
  final bool busy;
  final bool sending;
  final bool autofocus;

  @override
  State<PhoneSignInLayout> createState() => _PhoneSignInLayoutState();
}

class _PhoneSignInLayoutState extends State<PhoneSignInLayout> {
  final _phone = TextEditingController();

  String get _digits => _phone.text.trim();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (!isValidMaliPhoneDigits(_digits)) {
      showAmansiMessage(context, SignInStrings.of(context).phoneInvalid, tone: AmansiMessageTone.warning);
      return;
    }
    if (widget.consent?.require() ?? true) widget.onSendCode(toE164(_digits));
  }

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.of(context);
    final usePassword = widget.onUsePassword;
    return AmansiAuthLayout(
      header: widget.header,
      title: widget.title,
      description: widget.description,
      footer: widget.footer,
      children: [
        PhoneNumberField(
          controller: _phone,
          placeholder: strings.phoneHint,
          autofocus: widget.autofocus,
          onSubmitted: (_) => widget.busy ? null : _sendCode(),
        ),
        const SizedBox(height: AmansiSpacing.l),
        if (widget.consent case final consent?) ...[
          LegalConsentRow(consent: consent, onOpenPage: widget.onOpenPage!),
          const SizedBox(height: AmansiSpacing.m),
        ],
        ListenableBuilder(
          listenable: _phone,
          builder: (context, _) => AmansiButton(
            label: strings.sendCode,
            loading: widget.sending,
            onPressed: !widget.busy && isValidMaliPhoneDigits(_digits) ? _sendCode : null,
          ),
        ),
        const SizedBox(height: AmansiSpacing.s),
        Row(
          mainAxisAlignment: usePassword == null ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
          children: [
            if (usePassword != null)
              Flexible(
                child: AmansiTextButton(
                  fontSize: 14,
                  label: strings.usePassword,
                  onPressed: widget.busy ? null : usePassword,
                ),
              ),
            AmansiTextButton(fontSize: 14, label: strings.help, onPressed: widget.onHelp),
          ],
        ),
      ],
    );
  }
}
