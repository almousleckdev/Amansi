import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/env_config_provider.dart';
import '../providers/external_actions_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/network_providers.dart';

List<Override> customerCallOverrides() => callOverrides(
  basePath: '/api/v1/customer',
  dio: (ref) => ref.watch(apiClientProvider).dio,
  serverUrl: (ref) => ref.read(envConfigProvider).apiBaseUrl,
  pushes: (ref) => ref.watch(pushGatewayProvider),
  language: (ref) => ref.read(localeProvider).valueOrNull?.languageCode ?? 'fr',
  openSettings: (ref) => ref.read(externalActionsProvider).openAppSettings(),
);
