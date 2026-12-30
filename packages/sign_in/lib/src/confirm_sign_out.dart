import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/sign_in_strings.dart';

Future<bool> confirmSignOut(BuildContext context) {
  final strings = SignInStrings.of(context);
  return showAmansiConfirmationDialog(
    context: context,
    title: strings.signOutTitle,
    content: strings.signOutQuestion,
    confirmText: strings.signOut,
    cancelText: strings.cancel,
    isDestructive: true,
  );
}
