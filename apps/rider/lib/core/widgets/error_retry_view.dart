import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../network/api_error_localizer.dart';
import '../network/api_exception.dart';

class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = error;
    final message = failure is ApiException ? localizeApiError(context, failure) : l10n.errorGeneric;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AmansiIcon(AmansiIcons.error, size: 40, color: AmansiColors.textMuted),
            const SizedBox(height: AmansiSpacing.s),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AmansiSpacing.m),
            AmansiButton(label: l10n.retryAction, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
