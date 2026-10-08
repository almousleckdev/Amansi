import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/push/push_registration_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../user_auth/presentation/screens/phone_entry_screen.dart';

void _returnToSignIn(BuildContext context) {
  Navigator.of(
    context,
  ).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const PhoneEntryScreen()), (route) => false);
}

Future<void> confirmAndLogOut(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showAmansiConfirmationDialog(
    context: context,
    title: l10n.logOutConfirmTitle,
    content: l10n.logOutConfirmContent,
    confirmText: l10n.logOutAction,
    cancelText: l10n.cancelAction,
    isDestructive: true,
  );
  if (!confirmed) return;
  await ref.read(pushRegistrationProvider).stop();
  await _endServerSession(ref);
  await ref.read(authTokenStoreProvider).clear();
  if (!context.mounted) return;
  _returnToSignIn(context);
}

Future<void> _endServerSession(WidgetRef ref) async {
  final accessToken = await ref.read(authTokenStoreProvider).readAccessToken();
  if (accessToken == null) return;
  try {
    await ref.read(userAuthRepositoryProvider).logout(accessToken);
  } on ApiException catch (_) {
    return;
  }
}

Future<void> confirmAndDeleteAccount(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showAmansiConfirmationDialog(
    context: context,
    title: l10n.deleteAccountConfirmTitle,
    content: l10n.deleteAccountConfirmContent,
    confirmText: l10n.deleteAccountAction,
    cancelText: l10n.cancelAction,
    isDestructive: true,
  );
  if (!confirmed) return;
  try {
    await ref.read(pushRegistrationProvider).stop();
    await ref.read(customerProfileRepositoryProvider).deleteAccount();
    await ref.read(authTokenStoreProvider).clear();
    if (!context.mounted) return;
    _returnToSignIn(context);
  } on ApiException catch (_) {
    if (context.mounted) showAmansiMessage(context, l10n.errorGeneric);
  }
}
