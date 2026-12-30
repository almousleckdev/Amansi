import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';
import 'api_error_localizer.dart';

class ApiErrorRetry extends StatelessWidget {
  const ApiErrorRetry({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = error;
    return AmansiErrorRetry(
      message: failure is ApiException ? localizeApiError(context, failure) : ApiErrorStrings.of(context).generic,
      actionLabel: AppLocalizations.of(context).retryAction,
      onAction: onRetry,
    );
  }
}
