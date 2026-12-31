import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/show_api_error.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';

class DeleteUnregisteredAccountButton extends ConsumerWidget {
  const DeleteUnregisteredAccountButton({super.key, required this.onboardingToken});

  final String onboardingToken;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(vendorAuthRepositoryProvider).deleteAccount(onboardingToken);
    } on ApiException catch (failure) {
      if (context.mounted) {
        showApiError(context, failure, invalidCredentialsMessage: l10n.registrationExpiredMessage);
      }
      return;
    }
    if (!context.mounted) return;
    showAmansiMessage(context, l10n.accountDeletedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => DeleteAccountButton.withoutPassword(
    explanation: AppLocalizations.of(context).deleteUnregisteredAccountExplanation,
    onConfirmed: () => _delete(context, ref),
  );
}
