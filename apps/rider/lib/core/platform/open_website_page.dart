import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/env_config_provider.dart';
import '../providers/external_actions_provider.dart';

Future<void> openWebsitePage(BuildContext context, WidgetRef ref, String path) async {
  final page = websitePageUri(
    baseUrl: ref.read(envConfigProvider).websiteUrl,
    language: Localizations.localeOf(context).languageCode,
    path: path,
  );
  final opened = await ref.read(externalActionsProvider).openLink(page);
  if (!opened && context.mounted) {
    showAmansiMessage(context, AppLocalizations.of(context).linkOpenFailedMessage, tone: AmansiMessageTone.error);
  }
}
