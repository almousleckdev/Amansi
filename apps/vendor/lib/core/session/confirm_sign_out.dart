import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import 'session_controller.dart';

Future<void> confirmSignOut(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final session = ref.read(sessionProvider.notifier);
  final confirmed = await showAmansiConfirmationDialog(
    context: context,
    title: l10n.logoutConfirmTitle,
    content: l10n.logoutConfirmMessage,
    confirmText: l10n.logoutAction,
    cancelText: l10n.cancelAction,
    isDestructive: true,
  );
  if (confirmed) await session.signOut();
}
