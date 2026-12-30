import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import '../../../core/network/api_error_localizer.dart';
import '../../../l10n/generated/app_localizations.dart';

String orderErrorMessage(BuildContext context, ApiException failure) => failure.kind == ApiErrorKind.conflict
    ? AppLocalizations.of(context).orderChangedMessage
    : localizeApiError(context, failure);
