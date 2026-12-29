import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/sign_in_strings.dart';

Future<void> openLinkOrExplain(BuildContext context, Future<bool> Function(Uri uri) openLink, Uri uri) async {
  final opened = await openLink(uri);
  if (!opened && context.mounted) {
    showAmansiMessage(context, SignInStrings.of(context).linkFailed, tone: AmansiMessageTone.error);
  }
}
