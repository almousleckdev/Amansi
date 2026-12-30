import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/widgets.dart';

import 'open_link_or_explain.dart';
import 'show_sign_in_help.dart';

class AppLinks {
  const AppLinks({
    required this.websiteUrl,
    required this.supportPhone,
    required this.supportEmail,
    required this.openLink,
  });

  final String websiteUrl;
  final String supportPhone;
  final String supportEmail;
  final Future<bool> Function(Uri uri) openLink;

  Future<void> openPage(BuildContext context, String path) => openLinkOrExplain(
    context,
    openLink,
    websitePageUri(baseUrl: websiteUrl, language: Localizations.localeOf(context).languageCode, path: path),
  );

  Future<void> openHelp(BuildContext context, {VoidCallback? onUseCode, bool contactOnly = false}) => showSignInHelp(
    context,
    supportPhone: supportPhone,
    supportEmail: supportEmail,
    openLink: openLink,
    onUseCode: onUseCode,
    contactOnly: contactOnly,
  );
}
