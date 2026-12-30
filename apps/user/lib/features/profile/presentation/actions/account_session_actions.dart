import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/push/push_registration_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/session/session_restarter_provider.dart';
import '../../data/customer_profile_dto.dart';
import '../providers/customer_profile_provider.dart';

Future<void> logOut(WidgetRef ref) async {
  final session = ref.read(sessionRestarterProvider);
  await endSession(
    tokens: ref.read(authTokenStoreProvider),
    stopAlerts: ref.read(pushRegistrationProvider).stop,
    logOut: ref.read(userAuthRepositoryProvider).logout,
  );
  session.restart();
}

Future<void> confirmAndDeleteAccount(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final CustomerProfileDto profile;
  try {
    profile = await ref.read(customerProfileProvider.future);
  } on ApiException catch (error) {
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    return;
  }
  if (!context.mounted) return;
  String? password;
  if (profile.hasPassword) {
    password = await showAmansiPasswordConfirmationDialog(
      context: context,
      title: l10n.deleteAccountConfirmTitle,
      content: l10n.deleteAccountPasswordContent,
      passwordLabel: l10n.deleteAccountPasswordLabel,
      confirmText: l10n.deleteAccountAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (password == null) return;
  } else {
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.deleteAccountConfirmTitle,
      content: l10n.deleteAccountConfirmContent,
      confirmText: l10n.deleteAccountAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed) return;
  }
  try {
    await ref.read(pushRegistrationProvider).stop();
    await ref.read(customerProfileRepositoryProvider).deleteAccount(password: password);
    await ref.read(authTokenStoreProvider).clear();
    ref.read(sessionRestarterProvider).restart();
  } on ApiException catch (error) {
    if (!context.mounted) return;
    await ref.read(pushRegistrationProvider).start(locale: Localizations.localeOf(context).languageCode);
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  }
}
