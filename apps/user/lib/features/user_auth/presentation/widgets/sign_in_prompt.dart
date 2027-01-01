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
    return AmansiActionPrompt(
      icon: icon,
      title: title,
      message: message,
      actionLabel: l10n.signInOrCreateAccount,
      onAction: () => requireSignIn(context, ref),
    );
  }
}
