import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'sign_in_help_sheet.dart';

Future<void> showSignInHelp(
  BuildContext context, {
  required String supportPhone,
  required String supportEmail,
  required Future<bool> Function(Uri uri) openLink,
  VoidCallback? onUseCode,
  bool contactOnly = false,
}) => showAmansiModalSheet<void>(
  context: context,
  backgroundColor: AmansiColors.surface,
  builder: (_) => SignInHelpSheet(
    supportPhone: supportPhone,
    supportEmail: supportEmail,
    openLink: openLink,
    onUseCode: onUseCode,
    contactOnly: contactOnly,
  ),
);
