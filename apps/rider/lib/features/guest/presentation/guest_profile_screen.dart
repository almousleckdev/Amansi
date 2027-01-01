import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/settings_tiles.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'open_rider_sign_in.dart';

class GuestProfileScreen extends ConsumerWidget {
  const GuestProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AmansiProfilePage(
      header: AmansiProfileHeader(
        title: l10n.guestProfileTitle,
        subtitle: Text(l10n.guestProfileMessage, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
        onTap: () => openRiderSignIn(context),
      ),
      sections: [AmansiFeatureSection(title: l10n.helpAndSettingsSection, tiles: settingsTiles(context, ref))],
      footer: AmansiButton(label: l10n.guestSignInAction, onPressed: () => openRiderSignIn(context)),
    );
  }
}
