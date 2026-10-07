import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/locale_controller.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(localeProvider).valueOrNull ?? LocaleController.defaultLocale;
    final names = {'fr': l10n.languageFrench, 'en': l10n.languageEnglish};
    return RiderPage(
      title: l10n.languageTitle,
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
        children: [
          for (final locale in LocaleController.supported)
            AmansiSelectionTile(
              title: names[locale.languageCode]!,
              selected: locale.languageCode == current.languageCode,
              multiple: false,
              onChanged: () => ref.read(localeProvider.notifier).select(locale),
            ),
        ],
      ),
    );
  }
}
