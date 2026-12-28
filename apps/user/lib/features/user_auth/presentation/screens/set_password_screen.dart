import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/token_pair.dart';
import '../guest/follow_auth_state.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';

class SetPasswordScreen extends ConsumerStatefulWidget {
  const SetPasswordScreen({super.key, this.changing = false, this.pendingSession});

  final bool changing;
  final TokenPair? pendingSession;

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
    } else if (widget.pendingSession case final session?) {
      await notifier.setFirstPassword(newPassword, session);
    } else {
      await notifier.setPassword(newPassword);
    }
  }

  String _description(AppLocalizations l10n) {
    if (widget.changing) return l10n.changePasswordDescription;
    return widget.pendingSession == null ? l10n.createPasswordDescription : l10n.firstPasswordDescription;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authNotifierProvider);
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.successEvent == _successEvent) {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        Navigator.of(context).pop(true);
      } else {
        followAuthState(context, ref, next, invalidCredentialsMessage: l10n.currentPasswordIncorrect);
      }
    });

    return AmansiAuthLayout(
      title: widget.changing ? l10n.changePasswordTitle : l10n.setPasswordTitle,
      description: _description(l10n),
      children: [
        if (widget.changing) ...[
          PasswordField(
            controller: _currentPasswordController,
            placeholder: l10n.currentPasswordHint,
            textInputAction: TextInputAction.next,
            autofocus: true,
          ),
          const SizedBox(height: AmansiSpacing.m),
        ],
        PasswordField(
          controller: _newPasswordController,
          placeholder: l10n.newPasswordHint,
          errorText: _newPasswordError,
          textInputAction: TextInputAction.next,
          autofocus: !widget.changing,
        ),
        const SizedBox(height: AmansiSpacing.m),
        PasswordField(
          controller: _confirmPasswordController,
          placeholder: l10n.confirmPasswordHint,
          errorText: _confirmPasswordError,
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
    );
  }
}
