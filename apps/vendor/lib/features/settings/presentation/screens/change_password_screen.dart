import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/presentation/widgets/change_password_form.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ChangePasswordForm(
      title: l10n.changePasswordTitle,
      description: l10n.changePasswordDescription,
      onChanged: () {
        showAmansiMessage(context, l10n.passwordChangedMessage, tone: AmansiMessageTone.success);
        Navigator.of(context).pop();
      },
    );
  }
}
