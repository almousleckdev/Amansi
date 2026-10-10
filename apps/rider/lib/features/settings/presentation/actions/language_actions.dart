import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/locale_controller.dart';

Future<void> pickLanguage(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final names = {'fr': l10n.languageFrench, 'en': l10n.languageEnglish};
  final selected = await showAmansiChoiceSheet<Locale>(
    context: context,
    title: l10n.languageTitle,
    cancelLabel: l10n.cancelAction,
    choices: [
      for (final locale in LocaleController.supported) AmansiChoice(value: locale, label: names[locale.languageCode]!),
    ],
  );
  if (selected != null) await ref.read(localeProvider.notifier).select(selected);
}
