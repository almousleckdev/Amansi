import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/cache/image_cache_cleaner.dart';
import '../../../../core/platform/open_store_listing.dart';
import '../../../../core/providers/app_links_provider.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/widgets/grouped_row.dart';
import '../../../../core/widgets/grouped_section.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../diagnostics/presentation/screens/network_diagnostics_screen.dart';
import 'notification_settings_screen.dart';
import 'privacy_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.clearCache = clearImageCache});

  final VoidCallback clearCache;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _version;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = info.version);
  }

  void _clearCache(BuildContext context) {
    widget.clearCache();
    final l10n = AppLocalizations.of(context);
    showAmansiMessage(context, l10n.cacheClearedMessage, tone: AmansiMessageTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.settingsTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.languageFeatureLabel,
                value: AppLanguage.of(Localizations.localeOf(context)).label,
                onTap: () => pickLanguage(context, onChosen: ref.read(localeProvider.notifier).choose),
              ),
              GroupedRow(
                label: l10n.notificationSettingsTitle,
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => const NotificationSettingsScreen())),
              ),
              GroupedRow(label: l10n.clearCacheAction, onTap: () => _clearCache(context)),
              GroupedRow(
                label: l10n.networkDiagnosticsTitle,
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => const NetworkDiagnosticsScreen())),
              ),
              GroupedRow(
                label: l10n.privacyManagementTitle,
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrivacyScreen())),
              ),
              GroupedRow(
                label: l10n.termsOfUseTitle,
                onTap: () => ref.read(appLinksProvider).openPage(context, '/legal/terms'),
              ),
              GroupedRow(
                label: l10n.privacyPolicyAction,
                onTap: () => ref.read(appLinksProvider).openPage(context, '/legal/privacy'),
              ),
            ],
          ),
          const SizedBox(height: AmansiSpacing.m),
          GroupedSection(
            rows: [
              GroupedRow(label: l10n.rateUsTitle, onTap: () => openStoreListing(context, ref)),
              GroupedRow(
                label: l10n.aboutAmansiTitle,
                value: _version != null ? l10n.appVersionLabel(_version!) : null,
                showChevron: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
