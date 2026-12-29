import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import '../network/api_error_localizer.dart';

Future<void> refreshOrExplain(BuildContext context, Future<void> Function() refresh) async {
  try {
    await refresh();
  } on ApiException catch (error) {
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  }
}
