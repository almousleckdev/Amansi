import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/social_provider.dart';
import '../providers/auth_state.dart';
import 'apple_sign_in_button.dart';
import 'google_sign_in_button.dart';

class SocialSignInSection extends StatelessWidget {
  const SocialSignInSection({super.key, required this.state, required this.onSelected});

  final AuthState state;
  final ValueChanged<SocialProvider> onSelected;

  VoidCallback? _select(SocialProvider provider) => state.isLoading ? null : () => onSelected(provider);

  @override
  Widget build(BuildContext context) {
    const dividerColor = Color(0xFFE0E0E0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Container(height: 1, color: dividerColor)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                AppLocalizations.of(context).orContinueWith,
                style: const TextStyle(color: Color(0xFF8A8A8A), fontSize: 13),
              ),
            ),
            Expanded(child: Container(height: 1, color: dividerColor)),
          ],
        ),
        const SizedBox(height: 16),
        GoogleSignInButton(
          onPressed: _select(SocialProvider.google),
          loading: state.socialProvider == SocialProvider.google,
        ),
        if (isCupertinoPlatform(context)) ...[
          const SizedBox(height: 12),
          AppleSignInButton(
            onPressed: _select(SocialProvider.apple),
            loading: state.socialProvider == SocialProvider.apple,
          ),
        ],
      ],
    );
  }
}
