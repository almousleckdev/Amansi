import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/env_config_provider.dart';
import '../providers/link_opener_provider.dart';

Future<void> openSupport(BuildContext context, WidgetRef ref, {VoidCallback? onUseCode, bool contactOnly = false}) {
  final env = ref.read(envConfigProvider);
  return showSignInHelp(
    context,
    supportPhone: env.supportPhone,
    supportEmail: env.supportEmail,
    openLink: ref.read(linkOpenerProvider),
    onUseCode: onUseCode,
    contactOnly: contactOnly,
  );
}
