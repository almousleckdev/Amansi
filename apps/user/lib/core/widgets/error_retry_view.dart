import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../session/session_restarter_provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../network/api_error_localizer.dart';
import '../providers/network_providers.dart';

class ErrorRetryView extends ConsumerWidget {
  const ErrorRetryView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  Future<void> _logInAgain(BuildContext context, WidgetRef ref) async {
    await ref.read(authTokenStoreProvider).clear();
    ref.read(sessionRestarterProvider).restart();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final apiError = error;
    final isApiException = apiError is ApiException;
    final message = isApiException ? localizeApiError(context, apiError) : l10n.errorGeneric;
    final isSessionExpired = isApiException && apiError.kind == ApiErrorKind.sessionExpired;

    return AmansiErrorRetry(
      message: message,
      actionLabel: isSessionExpired ? l10n.logInAgainAction : l10n.tryAgainAction,
      onAction: isSessionExpired ? () => _logInAgain(context, ref) : onRetry,
    );
  }
}
