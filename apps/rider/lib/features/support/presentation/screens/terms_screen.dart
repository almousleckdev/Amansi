import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'terms_section_screen.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = [
      (l10n.termsSection1, l10n.termsBody1),
      (l10n.termsSection2, l10n.termsBody2),
      (l10n.termsSection3, l10n.termsBody3),
      (l10n.termsSection4, l10n.termsBody4),
      (l10n.termsSection5, l10n.termsBody5),
    ];
    return RiderPage(
      title: l10n.termsTitle,
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
        children: [
          for (final section in sections)
            AmansiTappable(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TermsSectionScreen(title: section.$1, body: section.$2),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.m),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        section.$1,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                      ),
                    ),
                    const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
