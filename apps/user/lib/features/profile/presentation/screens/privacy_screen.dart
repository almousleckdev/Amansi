import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/grouped_row.dart';
import '../../../../core/widgets/grouped_section.dart';
import '../../../../l10n/generated/app_localizations.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _personalizedContent = true;
  bool _personalizedAds = false;
  bool _recordingProtection = true;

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
        title: Text(l10n.privacyTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          _PrivacySectionLabel(l10n.personalInformationSectionTitle),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.personalInfoReviewTitle,
                subtitle: l10n.personalInfoReviewSubtitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
              GroupedRow(
                label: l10n.personalInfoDownloadTitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
            ],
          ),
          _PrivacySectionLabel(l10n.systemManagementSectionTitle),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.systemPermissionsTitle,
                subtitle: l10n.systemPermissionsSubtitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
            ],
          ),
          _PrivacySectionLabel(l10n.recommendationManagementSectionTitle),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.personalizedContentTitle,
                subtitle: l10n.personalizedContentSubtitle,
                showChevron: false,
                trailing: Switch.adaptive(
                  value: _personalizedContent,
                  onChanged: (value) => setState(() => _personalizedContent = value),
                ),
              ),
              GroupedRow(
                label: l10n.personalizedAdsTitle,
                subtitle: l10n.personalizedAdsSubtitle,
                showChevron: false,
                trailing: Switch.adaptive(
                  value: _personalizedAds,
                  onChanged: (value) => setState(() => _personalizedAds = value),
                ),
              ),
            ],
          ),
          _PrivacySectionLabel(l10n.privacyProtectionSectionTitle),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.recordingProtectionTitle,
                subtitle: l10n.recordingProtectionSubtitle,
                showChevron: false,
                trailing: Switch.adaptive(
                  value: _recordingProtection,
                  onChanged: (value) => setState(() => _recordingProtection = value),
                ),
              ),
            ],
          ),
          _PrivacySectionLabel(l10n.privacyNoticesSectionTitle),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.privacyPolicyAction,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
              GroupedRow(
                label: l10n.privacyPolicySummaryTitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
              GroupedRow(
                label: l10n.appPermissionsExplainedTitle,
                onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrivacySectionLabel extends StatelessWidget {
  const _PrivacySectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AmansiSpacing.m,
        AmansiSpacing.m,
        AmansiSpacing.m,
        AmansiSpacing.s,
      ),
      child: Text(
        label,
        style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
      ),
    );
  }
}
