import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../l10n/generated/app_localizations.dart';

Future<String?> askDeletionPassword(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAmansiPasswordConfirmationDialog(
    context: context,
    title: l10n.deleteAccountConfirmTitle,
    content: l10n.deleteAccountPasswordMessage,
    passwordLabel: l10n.deleteAccountPasswordLabel,
    confirmText: l10n.deleteAccountAction,
    cancelText: l10n.cancelAction,
    isDestructive: true,
  );
}
