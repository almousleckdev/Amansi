import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/expandable_text_item.dart';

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
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
        children: [
          for (final section in sections) ...[
            ExpandableTextItem(question: section.$1, answer: section.$2),
            const AmansiDivider(),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.m),
            child: Text(l10n.termsDraftNote, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          ),
        ],
      ),
    );
  }
}
