import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import 'api_error_localizer.dart';

void showApiError(BuildContext context, ApiException failure, {String? invalidCredentialsMessage}) => showAmansiMessage(
  context,
  localizeApiError(context, failure, invalidCredentialsMessage: invalidCredentialsMessage),
  tone: AmansiMessageTone.error,
);
