import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'open_registration_page.dart';

class NotRegisteredScreen extends ConsumerWidget {
  const NotRegisteredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AmansiAuthLayout(
      title: l10n.notRegisteredTitle,
      description: l10n.notRegisteredMessage,
      children: [
        AmansiButton(label: l10n.registerAction, onPressed: () => openRegistrationPage(context, ref)),
        const SizedBox(height: AmansiSpacing.s),
        AmansiButton(label: l10n.otherNumberAction, secondary: true, onPressed: () => Navigator.of(context).maybePop()),
      ],
    );
  }
}
