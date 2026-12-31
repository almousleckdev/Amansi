import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/sign_in_strings.dart';

Future<bool> confirmAccountDeletion(BuildContext context, {required String explanation}) {
  final strings = SignInStrings.of(context);
  return showAmansiConfirmationDialog(
    context: context,
    title: strings.deleteAccountTitle,
    content: explanation,
    confirmText: strings.deleteAccount,
    cancelText: strings.cancel,
    isDestructive: true,
  );
}
