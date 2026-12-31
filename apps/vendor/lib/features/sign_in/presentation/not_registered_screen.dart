import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../registration/presentation/restaurant_application_screen.dart';
import '../../registration/presentation/widgets/delete_unregistered_account_button.dart';

class NotRegisteredScreen extends StatelessWidget {
  const NotRegisteredScreen({super.key, required this.phoneNumber, required this.onboardingToken});

  final String phoneNumber;
  final String onboardingToken;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiAuthLayout(
      title: l10n.notRegisteredTitle,
      description: l10n.notRegisteredMessage,
      children: [
        AmansiButton(
          label: l10n.registerAction,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => RestaurantApplicationScreen(phoneNumber: phoneNumber, onboardingToken: onboardingToken),
            ),
          ),
        ),
        const SizedBox(height: AmansiSpacing.s),
        AmansiButton(label: l10n.otherNumberAction, secondary: true, onPressed: () => Navigator.of(context).maybePop()),
        const SizedBox(height: AmansiSpacing.s),
        DeleteUnregisteredAccountButton(onboardingToken: onboardingToken),
      ],
    );
  }
}
