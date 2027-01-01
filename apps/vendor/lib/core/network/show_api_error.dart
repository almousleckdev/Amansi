import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import 'api_error_localizer.dart';

void showApiError(
  BuildContext context,
  ApiException failure, {
  String? invalidCredentialsMessage,
  String? refusedMessage,
  String Function(BuildContext context, ApiException failure)? describe,
}) => showAmansiMessage(
  context,
  describe?.call(context, failure) ??
      localizeApiError(
        context,
        failure,
        invalidCredentialsMessage: invalidCredentialsMessage,
        refusedMessage: refusedMessage,
      ),
  tone: AmansiMessageTone.error,
);
