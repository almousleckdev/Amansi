import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/widgets.dart';

import 'open_link_or_explain.dart';
import 'strings/sign_in_strings.dart';

class SignInHelpSheet extends StatelessWidget {
  const SignInHelpSheet({
    super.key,
    required this.supportPhone,
    required this.supportEmail,
    required this.openLink,
    this.onUseCode,
    this.contactOnly = false,
  });

  final String supportPhone;
  final String supportEmail;
  final Future<bool> Function(Uri uri) openLink;
  final VoidCallback? onUseCode;
  final bool contactOnly;

  Future<void> _open(BuildContext context, Uri uri) => openLinkOrExplain(context, openLink, uri);

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.of(context);
    final useCode = onUseCode;
    return AmansiHelpSheet(
      title: contactOnly ? strings.helpContactTitle : strings.helpTitle,
      tips: contactOnly
          ? const []
          : [strings.helpTipCode, strings.helpTipWait, if (useCode != null) strings.helpTipPassword],
      shortcut: useCode == null
          ? null
          : AmansiHelpAction(
              label: strings.sendCode,
              onPressed: () {
                Navigator.of(context).pop();
                useCode();
              },
            ),
      contactTitle: contactOnly ? null : strings.helpContactTitle,
      contacts: [
        AmansiHelpContact(
          icon: AmansiIcons.phone,
          label: strings.callSupport,
          detail: supportPhone,
          onPressed: () => _open(context, phoneUri(supportPhone)),
        ),
        AmansiHelpContact(
          icon: AmansiIcons.chat,
          label: strings.whatsappSupport,
          detail: supportPhone,
          onPressed: () => _open(context, whatsappUri(supportPhone)),
        ),
        AmansiHelpContact(
          icon: AmansiIcons.mail,
          label: strings.emailSupport,
          detail: supportEmail,
          onPressed: () => _open(context, emailUri(supportEmail)),
        ),
      ],
    );
  }
}
