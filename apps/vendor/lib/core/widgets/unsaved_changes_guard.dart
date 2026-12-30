import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

class UnsavedChangesGuard extends StatelessWidget {
  const UnsavedChangesGuard({super.key, required this.hasChanges, required this.saving, required this.child});

  final bool hasChanges;
  final bool saving;
  final Widget child;

  Future<void> _askToLeave(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final leaves = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.leaveWithoutSavingTitle,
      content: l10n.leaveWithoutSavingMessage,
      confirmText: l10n.leaveWithoutSavingAction,
      cancelText: l10n.keepEditingAction,
      isDestructive: true,
    );
    if (leaves && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !hasChanges && !saving,
    onPopInvokedWithResult: (popped, _) {
      if (!popped && !saving) _askToLeave(context);
    },
    child: child,
  );
}
