import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import 'legal_consent_row.dart';
import 'sign_in_consent_controller.dart';
import 'strings/sign_in_strings.dart';

class PasswordSignInLayout extends StatefulWidget {
  const PasswordSignInLayout({
    super.key,
    required this.onSignIn,
    required this.onHelp,
    this.consent,
    this.onOpenPage,
    this.footer,
    this.busy = false,
    this.sending = false,
  }) : assert(consent == null || onOpenPage != null);

  final void Function(String phoneNumber, String password) onSignIn;
  final VoidCallback onHelp;
  final SignInConsentController? consent;
  final ValueChanged<String>? onOpenPage;
  final Widget? footer;
  final bool busy;
  final bool sending;

  @override
  State<PasswordSignInLayout> createState() => _PasswordSignInLayoutState();
}

class _PasswordSignInLayoutState extends State<PasswordSignInLayout> {
  final _phone = TextEditingController();
  final _password = TextEditingController();

  bool get _canSignIn => !widget.busy && isValidMaliPhoneDigits(_phone.text.trim()) && _password.text.isNotEmpty;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    if (!_canSignIn) return;
    if (widget.consent?.require() ?? true) widget.onSignIn(toE164(_phone.text.trim()), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.of(context);
    return AmansiAuthLayout(
      title: strings.passwordSignInTitle,
      footer: widget.footer,
      children: [
        PhoneNumberField(controller: _phone, placeholder: strings.phoneHint),
        const SizedBox(height: AmansiSpacing.m),
        PasswordField(
          controller: _password,
          placeholder: strings.passwordHint,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _signIn(),
        ),
        const SizedBox(height: AmansiSpacing.l),
        if (widget.consent case final consent?) ...[
          LegalConsentRow(consent: consent, onOpenPage: widget.onOpenPage!),
          const SizedBox(height: AmansiSpacing.m),
        ],
        ListenableBuilder(
          listenable: Listenable.merge([_phone, _password]),
          builder: (context, _) =>
              AmansiButton(label: strings.signIn, loading: widget.sending, onPressed: _canSignIn ? _signIn : null),
        ),
        const SizedBox(height: AmansiSpacing.s),
        Align(
          alignment: Alignment.centerRight,
          child: AmansiTextButton(fontSize: 14, label: strings.help, onPressed: widget.onHelp),
        ),
      ],
    );
  }
}
