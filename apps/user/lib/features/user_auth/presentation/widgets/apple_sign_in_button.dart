import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'social_sign_in_button.dart';

class AppleSignInButton extends StatelessWidget {
  const AppleSignInButton({super.key, required this.onPressed, this.loading = false});

  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SocialSignInButton(
      label: AppLocalizations.of(context).continueWithApple,
      logoAsset: 'assets/brands/apple_logo.svg',
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      borderColor: Colors.black,
      onPressed: onPressed,
      loading: loading,
    );
  }
}
