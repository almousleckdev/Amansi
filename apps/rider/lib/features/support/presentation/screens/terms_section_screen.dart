import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';

class TermsSectionScreen extends StatelessWidget {
  const TermsSectionScreen({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return RiderPage(
      title: title,
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          Text(body, style: const TextStyle(fontSize: 16, height: 1.5, color: AmansiColors.textPrimary)),
          const SizedBox(height: AmansiSpacing.l),
          Text(AppLocalizations.of(context).termsDraftNote, style: const TextStyle(color: AmansiColors.textMuted)),
        ],
      ),
    );
  }
}
