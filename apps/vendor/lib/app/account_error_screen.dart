import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_error_retry.dart';
import '../core/session/session_controller.dart';

class AccountErrorScreen extends ConsumerWidget {
  const AccountErrorScreen({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ApiErrorRetry(error: error, onRetry: onRetry),
            ),
            Padding(
              padding: const EdgeInsets.all(AmansiSpacing.l),
              child: SignOutButton(onSignOut: ref.read(sessionProvider.notifier).signOut),
            ),
          ],
        ),
      ),
    );
  }
}
