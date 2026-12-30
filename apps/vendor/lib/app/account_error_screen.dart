import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../core/network/api_error_retry.dart';
import '../core/session/sign_out_button.dart';

class AccountErrorScreen extends StatelessWidget {
  const AccountErrorScreen({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ApiErrorRetry(error: error, onRetry: onRetry),
            ),
            const Padding(padding: EdgeInsets.all(AmansiSpacing.l), child: SignOutButton()),
          ],
        ),
      ),
    );
  }
}
