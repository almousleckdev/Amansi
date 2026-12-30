import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/locale_provider.dart';
import '../providers/env_config_provider.dart';
import '../providers/external_actions_provider.dart';
import '../providers/network_providers.dart';
import 'support_requests_provider.dart';

List<Override> riderCallOverrides() => [
  ...callOverrides(
    basePath: '/api/v1/driver',
    dio: (ref) => ref.watch(apiClientProvider).dio,
    serverUrl: (ref) => ref.read(envConfigProvider).apiBaseUrl,
    pushes: (ref) => ref.watch(pushGatewayProvider),
    language: (ref) => AppLanguage.of(ref.read(localeProvider).valueOrNull).locale.languageCode,
    openSettings: (ref) => ref.read(externalActionsProvider).openAppSettings(),
  ),
  callHelpProvider.overrideWith(
    (ref) =>
        () => ref.read(supportRequestsProvider.notifier).state++,
  ),
];
