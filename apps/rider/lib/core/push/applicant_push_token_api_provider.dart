import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/network_providers.dart';

final applicantPushTokenApiProvider = Provider.autoDispose.family<PushTokenApi, String>(
  (ref, applicantToken) => ApiPushTokenApi(
    ref.watch(apiClientProvider),
    path: '/api/v1/driver/profile/push-token',
    bearerToken: applicantToken,
  ),
);
