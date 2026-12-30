import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_links_provider.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/rider_page.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/actions/language_actions.dart';
import '../../settings/presentation/providers/locale_controller.dart';
import 'open_rider_sign_in.dart';

class GuestProfileScreen extends ConsumerWidget {
  const GuestProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(localeProvider).valueOrNull ?? LocaleController.defaultLocale;
    return RiderPage(
      title: l10n.profileTitle,
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          Text(l10n.guestProfileTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: AmansiSpacing.xs),
          Text(l10n.guestProfileMessage, style: const TextStyle(color: AmansiColors.textMuted)),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(label: l10n.guestSignInAction, onPressed: () => openRiderSignIn(context)),
          const AmansiDivider(spacing: AmansiSpacing.m),
          MenuRow(
            icon: AmansiIcons.language,
            title: l10n.languageTitle,
            trailingText: language.languageCode == 'fr' ? l10n.languageFrench : l10n.languageEnglish,
            onTap: () => pickLanguage(context, ref),
          ),
          MenuRow(
            icon: AmansiIcons.document,
            title: l10n.termsTitle,
            onTap: () => ref.read(appLinksProvider).openPage(context, '/legal/terms'),
          ),
          MenuRow(
            icon: AmansiIcons.document,
            title: l10n.privacyPolicy,
            onTap: () => ref.read(appLinksProvider).openPage(context, '/legal/privacy'),
          ),
        ],
      ),
    );
  }
}
