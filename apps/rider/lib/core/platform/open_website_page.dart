import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/env_config_provider.dart';
import '../providers/external_actions_provider.dart';

Future<void> openWebsitePage(BuildContext context, WidgetRef ref, String path) async {
  final base = ref.read(envConfigProvider).websiteUrl;
  final language = Localizations.localeOf(context).languageCode;
  final opened = await ref.read(externalActionsProvider).openLink(Uri.parse('$base/$language$path'));
  if (!opened && context.mounted) {
    showAmansiMessage(context, AppLocalizations.of(context).linkOpenFailedMessage, tone: AmansiMessageTone.error);
  }
}
