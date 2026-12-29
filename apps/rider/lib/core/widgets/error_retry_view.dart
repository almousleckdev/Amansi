import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';
import '../network/api_error_localizer.dart';

class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = error;
    final message = failure is ApiException ? localizeApiError(context, failure) : l10n.errorGeneric;
    return AmansiErrorRetry(message: message, actionLabel: l10n.retryAction, onAction: onRetry);
  }
}
