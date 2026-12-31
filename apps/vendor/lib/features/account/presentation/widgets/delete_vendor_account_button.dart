import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/show_api_error.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_account.dart';

class DeleteVendorAccountButton extends ConsumerWidget {
  const DeleteVendorAccountButton({super.key, required this.account});

  final VendorAccount account;

  Future<void> _delete(BuildContext context, WidgetRef ref, String password) async {
    try {
      await ref.read(sessionProvider.notifier).deleteAccount(password);
    } on ApiException catch (failure) {
      if (context.mounted) showApiError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DeleteAccountButton(
      title: account.isOwner ? l10n.closeRestaurantTitle : null,
      explanation: account.isOwner ? l10n.closeRestaurantExplanation : l10n.leaveTeamExplanation,
      onDelete: (password) => _delete(context, ref, password),
    );
  }
}
