import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/network_providers.dart';
import 'api_push_token_api.dart';

final applicantPushTokenApiProvider = Provider.autoDispose.family<PushTokenApi, String>(
  (ref, applicantToken) => ApiPushTokenApi.forApplicant(ref.watch(apiClientProvider), applicantToken),
);
