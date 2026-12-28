import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'social_sign_in_button.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.onPressed, this.loading = false});

  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SocialSignInButton(
      label: AppLocalizations.of(context).continueWithGoogle,
      logoAsset: 'assets/brands/google_g.svg',
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF1F1F1F),
      borderColor: const Color(0xFF747775),
      onPressed: onPressed,
      loading: loading,
    );
  }
}
