import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../l10n/generated/app_localizations.dart';

class TodayStatsError extends StatelessWidget {
  const TodayStatsError({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = error;
    return GlassPanel(
      radius: 14,
      padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              failure is ApiException ? localizeApiError(context, failure) : l10n.errorGeneric,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          AmansiButton(label: l10n.retryAction, compact: true, onPressed: onRetry),
        ],
      ),
    );
  }
}
