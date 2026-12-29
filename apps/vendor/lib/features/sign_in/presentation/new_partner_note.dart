import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'open_registration_page.dart';

class NewPartnerNote extends ConsumerWidget {
  const NewPartnerNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AmansiDivider(),
        const SizedBox(height: AmansiSpacing.m),
        Text(
          l10n.newPartnerTitle,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
        ),
        const SizedBox(height: AmansiSpacing.xs),
        Text(l10n.newPartnerMessage, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
        AmansiTextButton(fontSize: 14, label: l10n.registerAction, onPressed: () => openRegistrationPage(context, ref)),
      ],
    );
  }
}
