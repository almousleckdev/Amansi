import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/env_config_provider.dart';
import '../../../core/providers/link_opener_provider.dart';

Future<void> openRegistrationPage(BuildContext context, WidgetRef ref) => openLinkOrExplain(
  context,
  ref.read(linkOpenerProvider),
  websitePageUri(
    baseUrl: ref.read(envConfigProvider).websiteUrl,
    language: Localizations.localeOf(context).languageCode,
    path: '/apply/vendor',
  ),
);
