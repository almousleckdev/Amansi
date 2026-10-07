import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';

class SetPasswordScreen extends ConsumerStatefulWidget {
  const SetPasswordScreen({super.key, this.changing = false});

  final bool changing;

  @override
  ConsumerState<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends ConsumerState<SetPasswordScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _newPasswordError;
  String? _confirmPasswordError;

  String get _successEvent => widget.changing ? 'changePassword' : 'setPassword';

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final l10n = AppLocalizations.of(context);
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    setState(() {
      _newPasswordError = newPassword.length < 8 ? l10n.passwordTooShort : null;
      _confirmPasswordError = confirmPassword != newPassword ? l10n.passwordsDoNotMatch : null;
    });

    if (_newPasswordError != null || _confirmPasswordError != null) return;

    final notifier = ref.read(authNotifierProvider.notifier);
    if (widget.changing) {
      await notifier.changePassword(_currentPasswordController.text, newPassword);
    } else {
      await notifier.setPassword(newPassword);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.successEvent == _successEvent) {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        Navigator.of(context).pop(true);
      }
    });

    final l10n = AppLocalizations.of(context);
    final apiError = authState.error == null
        ? null
        : localizeApiError(context, authState.error!, invalidCredentialsMessage: l10n.currentPasswordIncorrect);

    return AmansiScaffold(
      title: widget.changing ? l10n.changePasswordTitle : l10n.setPasswordTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.l, vertical: AmansiSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.changing ? l10n.changePasswordDescription : l10n.createPasswordDescription,
              style: const TextStyle(color: AmansiColors.textMuted),
            ),
            const SizedBox(height: AmansiSpacing.l),
            if (widget.changing) ...[
              PasswordField(
                controller: _currentPasswordController,
                placeholder: l10n.currentPasswordHint,
                errorText: apiError,
                autofocus: true,
              ),
              const SizedBox(height: AmansiSpacing.m),
            ],
            PasswordField(
              controller: _newPasswordController,
              placeholder: l10n.newPasswordHint,
              errorText: _newPasswordError,
              autofocus: !widget.changing,
            ),
            const SizedBox(height: AmansiSpacing.m),
            PasswordField(
              controller: _confirmPasswordController,
              placeholder: l10n.confirmPasswordHint,
              errorText: widget.changing ? _confirmPasswordError : (apiError ?? _confirmPasswordError),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleSave(),
            ),
            const SizedBox(height: AmansiSpacing.l),
            AmansiButton(
              label: l10n.savePasswordButton,
              loading: authState.isLoading,
              onPressed: authState.isLoading ? null : _handleSave,
            ),
          ],
        ),
      ),
    );
  }
}
