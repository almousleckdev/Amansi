import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';

import '../core/network/api_error_localizer.dart';
import '../core/session/sign_out_button.dart';
import '../l10n/generated/app_localizations.dart';

class AccountErrorScreen extends StatelessWidget {
  const AccountErrorScreen({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = error;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AmansiErrorRetry(
                message: failure is ApiException
                    ? localizeApiError(context, failure)
                    : ApiErrorStrings.of(context).generic,
                actionLabel: AppLocalizations.of(context).retryAction,
                onAction: onRetry,
              ),
            ),
            const Padding(padding: EdgeInsets.all(AmansiSpacing.l), child: SignOutButton()),
          ],
        ),
      ),
    );
  }
}
