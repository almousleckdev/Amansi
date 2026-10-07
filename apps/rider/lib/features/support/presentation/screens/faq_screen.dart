import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/expandable_text_item.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = [
      (l10n.faqQuestion1, l10n.faqAnswer1),
      (l10n.faqQuestion2, l10n.faqAnswer2),
      (l10n.faqQuestion3, l10n.faqAnswer3),
      (l10n.faqQuestion4, l10n.faqAnswer4),
    ];
    return RiderPage(
      title: l10n.faqTitle,
      showBack: true,
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const AmansiDivider(),
        itemBuilder: (context, index) => ExpandableTextItem(question: entries[index].$1, answer: entries[index].$2),
      ),
    );
  }
}
