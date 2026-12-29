import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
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
  String get _successEvent => widget.changing ? 'changePassword' : 'setPassword';

  Future<void> _save(String currentPassword, String newPassword) async {
    final notifier = ref.read(authNotifierProvider.notifier);
    if (widget.changing) {
      await notifier.changePassword(currentPassword, newPassword);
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
        followAuthState(context, ref, next, invalidCredentialsMessage: SignInStrings.of(context).currentPasswordIncorrect);
      }
    });

    return NewPasswordLayout(
      title: widget.changing ? l10n.changePasswordTitle : l10n.setPasswordTitle,
      description: _description(l10n),
      asksCurrent: widget.changing,
      saving: authState.isLoading,
      onSave: _save,
    );
  }
}
