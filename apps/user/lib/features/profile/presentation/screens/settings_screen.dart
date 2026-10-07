import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../core/cache/image_cache_cleaner.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/widgets/grouped_row.dart';
import '../../../../core/widgets/grouped_section.dart';
import '../../../../l10n/generated/app_localizations.dart';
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

  Future<void> _pickLanguage() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAmansiChoiceSheet<Locale>(
      context: context,
      title: l10n.languageScreenTitle,
      cancelLabel: l10n.cancelAction,
      choices: [
        AmansiChoice(value: const Locale('fr'), label: l10n.frenchLanguageLabel),
        AmansiChoice(value: const Locale('en'), label: l10n.englishLanguageLabel),
      ],
    );
    if (selected != null) await ref.read(localeProvider.notifier).setLocale(selected);
  }

  void _clearCache(BuildContext context) {
    widget.clearCache();
    final l10n = AppLocalizations.of(context);
    showAmansiMessage(context, l10n.cacheClearedMessage);
  }

  void _showComingSoon(BuildContext context, String message) {
    showAmansiMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.settingsTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.languageFeatureLabel,
                value: Localizations.localeOf(context).languageCode == 'fr'
                    ? l10n.frenchLanguageLabel
                    : l10n.englishLanguageLabel,
                onTap: _pickLanguage,
              ),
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
