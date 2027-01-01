import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../providers/app_links_provider.dart';
import '../providers/locale_provider.dart';

List<AmansiFeatureTile> settingsTiles(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final links = ref.read(appLinksProvider);
  return [
    AmansiFeatureTile(
      icon: AmansiIcons.language,
      label: l10n.languageTitle,
      onTap: () => pickLanguage(context, onChosen: ref.read(localeProvider.notifier).choose),
    ),
    AmansiFeatureTile(
      icon: AmansiIcons.document,
      label: l10n.termsTitle,
      onTap: () => links.openPage(context, '/legal/terms'),
    ),
    AmansiFeatureTile(
      icon: AmansiIcons.shield,
      label: l10n.privacyPolicy,
      onTap: () => links.openPage(context, '/legal/privacy'),
    ),
  ];
}
