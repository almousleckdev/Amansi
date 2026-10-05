import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/generated/app_localizations.dart';

class ComingSoonTab extends StatelessWidget {
  const ComingSoonTab({super.key, required this.title});

  static const _sheetRadius = 24.0;

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AmansiColors.primary,
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.all(AmansiSpacing.l),
                  child: Text(
                    title,
                    style: const TextStyle(color: AmansiColors.surface, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
                child: ColoredBox(
                  color: AmansiColors.surface,
                  child: Center(
                    child: Text(l10n.featureComingSoonMessage, style: const TextStyle(color: AmansiColors.textMuted)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
