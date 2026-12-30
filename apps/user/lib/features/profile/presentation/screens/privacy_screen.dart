import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_links_provider.dart';
import '../../../../core/providers/env_config_provider.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/widgets/grouped_row.dart';
import '../../../../core/widgets/grouped_section.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../actions/account_session_actions.dart';
import 'my_account_screen.dart';

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  Future<void> _reviewInformation(BuildContext context, WidgetRef ref) async {
    if (!await requireSignIn(context, ref)) return;
    if (context.mounted) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyAccountScreen()));
    }
  }

  Future<void> _requestCopy(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final email = ref.read(envConfigProvider).privacyEmail;
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {'subject': l10n.dataCopyRequestSubject, 'body': l10n.dataCopyRequestBody},
    );
    final opened = await ref.read(externalActionsProvider).openLink(uri);
    if (!opened && context.mounted) {
      showAmansiMessage(context, l10n.linkOpenFailedMessage, tone: AmansiMessageTone.error);
    }
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    if (!await requireSignIn(context, ref)) return;
    if (context.mounted) await confirmAndDeleteAccount(context, ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.privacyTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          _PrivacySectionLabel(l10n.personalInformationSectionTitle),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.personalInfoReviewTitle,
                subtitle: l10n.personalInfoReviewSubtitle,
                onTap: () => _reviewInformation(context, ref),
              ),
              GroupedRow(
                label: l10n.personalInfoDownloadTitle,
                subtitle: l10n.personalInfoDownloadSubtitle,
                onTap: () => _requestCopy(context, ref),
              ),
              GroupedRow(
                label: l10n.deleteAccountAction,
                labelColor: AmansiColors.danger,
                onTap: () => _deleteAccount(context, ref),
              ),
            ],
          ),
          _PrivacySectionLabel(l10n.systemManagementSectionTitle),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.systemPermissionsTitle,
                subtitle: l10n.systemPermissionsSubtitle,
                onTap: () => ref.read(externalActionsProvider).openAppSettings(),
              ),
            ],
          ),
          _PrivacySectionLabel(l10n.privacyNoticesSectionTitle),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.privacyPolicyAction,
                onTap: () => ref.read(appLinksProvider).openPage(context, '/legal/privacy'),
              ),
              GroupedRow(
                label: l10n.termsOfUseTitle,
                onTap: () => ref.read(appLinksProvider).openPage(context, '/legal/terms'),
              ),
              GroupedRow(
                label: l10n.cookiesPolicyTitle,
                onTap: () => ref.read(appLinksProvider).openPage(context, '/legal/cookies'),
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
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s),
      child: Text(label, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
    );
  }
}
