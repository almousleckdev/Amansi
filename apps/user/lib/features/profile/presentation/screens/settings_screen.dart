import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../core/cache/image_cache_cleaner.dart';
import '../../../../core/widgets/grouped_row.dart';
import '../../../../core/widgets/grouped_section.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'privacy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.clearCache = clearImageCache});

  final VoidCallback clearCache;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.cacheClearedMessage)));
  }

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: const AmansiBackButton(),
        title: Text(l10n.settingsTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.clearCacheAction,
                onTap: () => _clearCache(context),
              ),
              GroupedRow(
                label: l10n.networkDiagnosticsTitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
              GroupedRow(
                label: l10n.privacyManagementTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const PrivacyScreen()),
                ),
              ),
              GroupedRow(
                label: l10n.personalInfoCollectionListTitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
              GroupedRow(
                label: l10n.thirdPartyDataSharingTitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
              GroupedRow(
                label: l10n.generalSettingsTitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
            ],
          ),
          const SizedBox(height: AmansiSpacing.m),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.rateUsTitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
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
