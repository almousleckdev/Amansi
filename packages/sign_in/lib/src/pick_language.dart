import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import 'strings/sign_in_strings.dart';

Future<void> pickLanguage(BuildContext context, {required Future<void> Function(Locale locale) onChosen}) async {
  final strings = SignInStrings.of(context);
  final language = await showAmansiChoiceSheet(
    context: context,
    title: strings.languageTitle,
    cancelLabel: strings.cancel,
    choices: [for (final language in AppLanguage.values) AmansiChoice(value: language, label: language.label)],
  );
  if (language != null) await onChosen(language.locale);
}
