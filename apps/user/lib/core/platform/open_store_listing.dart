import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/env_config_provider.dart';
import '../providers/external_actions_provider.dart';

Future<void> openStoreListing(BuildContext context, WidgetRef ref) async {
  final env = ref.read(envConfigProvider);
  final storeUrl = defaultTargetPlatform == TargetPlatform.iOS ? env.appStoreUrl : env.playStoreUrl;
  final target = storeUrl.isEmpty ? env.websiteUrl : storeUrl;
  final opened = await ref.read(externalActionsProvider).openLink(Uri.parse(target));
  if (!opened && context.mounted) {
    showAmansiMessage(context, AppLocalizations.of(context).linkOpenFailedMessage, tone: AmansiMessageTone.error);
  }
}
