import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_action_runner.dart';
import '../../../core/session/session_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'vendor_account_provider.dart';

class FirstPasswordScreen extends ConsumerStatefulWidget {
  const FirstPasswordScreen({super.key});

  @override
  ConsumerState<FirstPasswordScreen> createState() => _FirstPasswordScreenState();
}

class _FirstPasswordScreenState extends ConsumerState<FirstPasswordScreen> with ApiActionRunner {
  Future<void> _save(String currentPassword, String newPassword) async {
    if (newPassword == currentPassword) {
      showAmansiMessage(context, AppLocalizations.of(context).newPasswordUnchanged, tone: AmansiMessageTone.warning);
      return;
    }
    await run(() => ref.read(vendorAccountProvider.notifier).changePassword(currentPassword, newPassword));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NewPasswordLayout(
      title: l10n.firstPasswordTitle,
      description: l10n.firstPasswordDescription,
      asksCurrent: true,
      saving: busy,
      onSave: _save,
      footer: SignOutButton(onSignOut: ref.read(sessionProvider.notifier).signOut),
    );
  }
}
