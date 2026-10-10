import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../guest/require_sign_in.dart';

class SignInPrompt extends ConsumerWidget {
  const SignInPrompt({super.key, required this.icon, required this.title, required this.message});

  final AmansiIconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmansiIcon(icon, size: 48, color: AmansiColors.primary),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AmansiSpacing.s),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AmansiColors.textMuted),
            ),
            const SizedBox(height: AmansiSpacing.l),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(label: l10n.signInOrCreateAccount, onPressed: () => requireSignIn(context, ref)),
            ),
          ],
        ),
      ),
    );
  }
}
