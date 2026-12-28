import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/platform/open_website_page.dart';
import '../../../../core/providers/env_config_provider.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/widgets/grouped_row.dart';
import '../../../../core/widgets/grouped_section.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../feedback/presentation/screens/feedback_screen.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';

class CustomerSupportScreen extends ConsumerWidget {
  const CustomerSupportScreen({super.key});

  Future<void> _chat(BuildContext context, WidgetRef ref) async {
    if (!await requireSignIn(context, ref)) return;
    if (!context.mounted) return;
    final failure = await ChatNavigation.openSupport(context, ref);
    if (failure != null && context.mounted) {
      showAmansiMessage(context, AppLocalizations.of(context).chatUnavailableMessage, tone: AmansiMessageTone.error);
    }
  }

  Future<void> _open(BuildContext context, WidgetRef ref, Uri uri) async {
    final opened = await ref.read(externalActionsProvider).openLink(uri);
    if (!opened && context.mounted) {
      showAmansiMessage(context, AppLocalizations.of(context).linkOpenFailedMessage, tone: AmansiMessageTone.error);
    }
  }

  Future<void> _feedback(BuildContext context, WidgetRef ref) async {
    if (!await requireSignIn(context, ref)) return;
    if (context.mounted) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FeedbackScreen()));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(envConfigProvider);
    final whatsapp = Uri.https('wa.me', '/${env.supportPhone.replaceAll(RegExp(r'\D'), '')}');
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.customerSupportTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          Text(l10n.supportIntro, style: const TextStyle(color: AmansiColors.textMuted, height: 1.4)),
          const SizedBox(height: AmansiSpacing.m),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.supportChatRow,
                subtitle: l10n.supportChatRowHint,
                onTap: () => _chat(context, ref),
              ),
              GroupedRow(
                label: l10n.callSupportAction,
                subtitle: env.supportPhone,
                onTap: () => ref.read(externalActionsProvider).call(env.supportPhone),
              ),
              GroupedRow(
                label: l10n.whatsappSupportAction,
                subtitle: env.supportPhone,
                onTap: () => _open(context, ref, whatsapp),
              ),
              GroupedRow(
                label: l10n.emailSupportAction,
                subtitle: env.supportEmail,
                onTap: () => _open(context, ref, Uri(scheme: 'mailto', path: env.supportEmail)),
              ),
            ],
          ),
          const SizedBox(height: AmansiSpacing.l),
          GroupedSection(
            rows: [
              GroupedRow(
                label: l10n.supportHelpCenterRow,
                subtitle: l10n.supportHelpCenterRowHint,
                onTap: () => openWebsitePage(context, ref, '/help'),
              ),
              GroupedRow(
                label: l10n.helpFeedbackTitle,
                subtitle: l10n.supportFeedbackRowHint,
                onTap: () => _feedback(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
