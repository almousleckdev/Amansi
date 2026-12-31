import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/sign_in_strings.dart';

Future<String?> askDeletionPassword(BuildContext context, {String? title, String? explanation}) {
  final strings = SignInStrings.of(context);
  return showAmansiPasswordConfirmationDialog(
    context: context,
    title: title ?? strings.deleteAccountTitle,
    content: explanation ?? strings.deleteAccountExplanation,
    passwordLabel: strings.passwordLabel,
    confirmText: strings.deleteAccount,
    cancelText: strings.cancel,
    isDestructive: true,
  );
}
