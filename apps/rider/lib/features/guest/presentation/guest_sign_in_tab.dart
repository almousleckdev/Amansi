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
      body: Center(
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
                child: AmansiButton(label: l10n.guestSignInAction, onPressed: () => openRiderSignIn(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
