import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'applicant_push_token_api_provider.dart';
import 'push_gateway_provider.dart';

final applicantPushRegistrationProvider = Provider.autoDispose.family<PushRegistration, String>(
  (ref, applicantToken) => PushRegistration(
    gateway: ref.watch(pushGatewayProvider),
    api: ref.watch(applicantPushTokenApiProvider(applicantToken)),
  ),
);
