import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import 'strings/sign_in_strings.dart';

class NewPasswordLayout extends StatefulWidget {
  const NewPasswordLayout({
    super.key,
    required this.title,
    required this.description,
    required this.onSave,
    this.asksCurrent = false,
    this.saving = false,
    this.saveLabel,
    this.agreements = const [],
    this.agreed = true,
    this.footer,
  });

  final String title;
  final String description;
  final void Function(String currentPassword, String newPassword) onSave;
  final bool asksCurrent;
  final bool saving;
  final String? saveLabel;
  final List<Widget> agreements;
  final bool agreed;
  final Widget? footer;

  @override
  State<NewPasswordLayout> createState() => _NewPasswordLayoutState();
}

class _NewPasswordLayoutState extends State<NewPasswordLayout> {
  static const _minimumLength = 8;

  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirmation = TextEditingController();

  String? _newError;
  String? _confirmationError;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _save() {
    if (widget.saving) return;
    final strings = SignInStrings.of(context);
    setState(() {
      _newError = _new.text.length < _minimumLength ? strings.passwordTooShort : null;
      _confirmationError = _confirmation.text != _new.text ? strings.passwordsDoNotMatch : null;
    });
    if (_newError == null && _confirmationError == null) widget.onSave(_current.text, _new.text);
  }

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.of(context);
    return AmansiAuthLayout(
      title: widget.title,
      description: widget.description,
      footer: widget.footer,
      children: [
        if (widget.asksCurrent) ...[
          PasswordField(
            controller: _current,
            placeholder: strings.currentPasswordHint,
            textInputAction: TextInputAction.next,
            autofocus: true,
          ),
          const SizedBox(height: AmansiSpacing.m),
        ],
        PasswordField(
          controller: _new,
          placeholder: strings.newPasswordHint,
          errorText: _newError,
          textInputAction: TextInputAction.next,
          autofocus: !widget.asksCurrent,
        ),
        const SizedBox(height: AmansiSpacing.m),
        PasswordField(
          controller: _confirmation,
          placeholder: strings.confirmPasswordHint,
          errorText: _confirmationError,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: AmansiSpacing.l),
        if (widget.agreements.isNotEmpty) ...[...widget.agreements, const SizedBox(height: AmansiSpacing.l)],
        AmansiButton(
          label: widget.saveLabel ?? strings.savePassword,
          loading: widget.saving,
          onPressed: widget.saving || !widget.agreed ? null : _save,
        ),
      ],
    );
  }
}
