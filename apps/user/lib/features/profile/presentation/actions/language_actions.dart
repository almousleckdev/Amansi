import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

Future<void> pickLanguage(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final selected = await showAmansiChoiceSheet<Locale>(
    context: context,
    title: l10n.languageScreenTitle,
    cancelLabel: l10n.cancelAction,
    choices: [
      AmansiChoice(value: const Locale('fr'), label: l10n.frenchLanguageLabel),
      AmansiChoice(value: const Locale('en'), label: l10n.englishLanguageLabel),
    ],
  );
  if (selected != null) await ref.read(localeProvider.notifier).setLocale(selected);
}
