import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/rider_page.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'open_rider_sign_in.dart';

class GuestSignInTab extends StatelessWidget {
  const GuestSignInTab({
    super.key,
    required this.pageTitle,
    required this.icon,
    required this.title,
    required this.message,
  });

  final String pageTitle;
  final AmansiIconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RiderPage(
      title: pageTitle,
      body: AmansiActionPrompt(
        icon: icon,
        title: title,
        message: message,
        actionLabel: l10n.guestSignInAction,
        onAction: () => openRiderSignIn(context),
      ),
    );
  }
}
