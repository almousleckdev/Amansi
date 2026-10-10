import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/rider_page.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'open_rider_sign_in.dart';

class GuestHomeScreen extends StatelessWidget {
  const GuestHomeScreen({super.key});

  Widget _step(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AmansiColors.primary, shape: BoxShape.circle),
            child: Text(
              '$number',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RiderPage(
      title: l10n.homeTabLabel,
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        children: [
          Text(l10n.guestHomeTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: AmansiSpacing.s),
          Text(l10n.guestHomeSubtitle, style: const TextStyle(color: AmansiColors.textMuted, height: 1.4)),
          const SizedBox(height: AmansiSpacing.l),
          _step(1, l10n.guestStepApply),
          _step(2, l10n.guestStepReview),
          _step(3, l10n.guestStepEarn),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(label: l10n.guestSignInAction, onPressed: () => openRiderSignIn(context)),
        ],
      ),
    );
  }
}
