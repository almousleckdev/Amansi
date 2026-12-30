import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'env_config_provider.dart';
import 'link_opener_provider.dart';

final appLinksProvider = Provider<AppLinks>((ref) {
  final env = ref.watch(envConfigProvider);
  return AppLinks(
    websiteUrl: env.websiteUrl,
    supportPhone: env.supportPhone,
    supportEmail: env.supportEmail,
    openLink: ref.watch(linkOpenerProvider),
  );
});
