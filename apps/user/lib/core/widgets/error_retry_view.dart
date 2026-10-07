import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/user_auth/presentation/screens/phone_entry_screen.dart';
import '../../l10n/generated/app_localizations.dart';
import '../network/api_error_localizer.dart';
import '../network/api_error_kind.dart';
import '../network/api_exception.dart';
import '../providers/network_providers.dart';

class ErrorRetryView extends ConsumerWidget {
  const ErrorRetryView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  Future<void> _logInAgain(BuildContext context, WidgetRef ref) async {
    await ref.read(authTokenStoreProvider).clear();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const PhoneEntryScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final apiError = error;
    final isApiException = apiError is ApiException;
    final message = isApiException ? localizeApiError(context, apiError) : l10n.errorGeneric;
    final isSessionExpired = isApiException && apiError.kind == ApiErrorKind.sessionExpired;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AmansiIcon(AmansiIcons.error, size: 40),
          const SizedBox(height: 8),
          Text(message),
          const SizedBox(height: 12),
          if (isSessionExpired)
            AmansiButton(
              label: l10n.logInAgainAction,
              onPressed: () => _logInAgain(context, ref),
            )
          else
            AmansiButton(label: l10n.tryAgainAction, onPressed: onRetry),
        ],
      ),
    );
  }
}
