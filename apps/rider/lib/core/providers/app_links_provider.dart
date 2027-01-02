import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'env_config_provider.dart';
import 'external_actions_provider.dart';

final appLinksProvider = Provider<AppLinks>(
  (ref) => AppLinks.of(ref.watch(envConfigProvider), openLink: ref.watch(externalActionsProvider).openLink),
);
