import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/env_config_provider.dart';
import '../../../../core/providers/external_actions_provider.dart';

Future<void> openSignInHelp(BuildContext context, WidgetRef ref, {VoidCallback? onUseCode}) {
  final env = ref.read(envConfigProvider);
  return showSignInHelp(
    context,
    supportPhone: env.supportPhone,
    supportEmail: env.supportEmail,
    openLink: ref.read(externalActionsProvider).openLink,
    onUseCode: onUseCode,
  );
}
