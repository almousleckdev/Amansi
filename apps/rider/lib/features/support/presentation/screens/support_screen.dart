import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/support_category.dart';
import '../providers/support_contacts_provider.dart';
import 'emergency_screen.dart';
import 'faq_screen.dart';
import 'feedback_screen.dart';
import 'report_issue_screen.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _callSupport(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final phone = (await ref.read(supportContactsProvider.future)).supportPhone;
    if (phone == null) {
      if (context.mounted) showAmansiMessage(context, l10n.supportPhoneUnavailable, tone: AmansiMessageTone.warning);
      return;
    }
    final opened = await ref.read(externalActionsProvider).call(phone);
    if (!opened && context.mounted) showAmansiMessage(context, l10n.callFailed, tone: AmansiMessageTone.error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return RiderPage(
      title: l10n.supportTitle,
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
        children: [
          AmansiMenuRow(
            icon: AmansiIcons.help,
            title: l10n.faqTitle,
            subtitle: l10n.faqSubtitle,
            onTap: () => _open(context, const FaqScreen()),
          ),
          AmansiMenuRow(
            icon: AmansiIcons.phone,
            title: l10n.contactSupportTitle,
            subtitle: l10n.contactSupportSubtitle,
            onTap: () => _callSupport(context, ref),
          ),
          AmansiMenuRow(
            icon: AmansiIcons.deliveries,
            title: l10n.issueDeliveryTitle,
            subtitle: l10n.issueDeliverySubtitle,
            onTap: () => _open(context, const ReportIssueScreen(category: SupportCategory.deliveryIssue)),
          ),
          AmansiMenuRow(
            icon: AmansiIcons.profile,
            title: l10n.issueCustomerTitle,
            subtitle: l10n.issueCustomerSubtitle,
            onTap: () => _open(context, const ReportIssueScreen(category: SupportCategory.customerIssue)),
          ),
          AmansiMenuRow(
            icon: AmansiIcons.restaurant,
            title: l10n.issueRestaurantTitle,
            subtitle: l10n.issueRestaurantSubtitle,
            onTap: () => _open(context, const ReportIssueScreen(category: SupportCategory.restaurantIssue)),
          ),
          AmansiMenuRow(
            icon: AmansiIcons.rider,
            title: l10n.accidentTitle,
            subtitle: l10n.accidentSubtitle,
            onTap: () => _open(context, const EmergencyScreen()),
          ),
          AmansiMenuRow(
            icon: AmansiIcons.cart,
            title: l10n.lostOrderTitle,
            subtitle: l10n.lostOrderSubtitle,
            onTap: () => _open(context, const ReportIssueScreen(category: SupportCategory.lostOrder)),
          ),
          AmansiMenuRow(
            icon: AmansiIcons.help,
            title: l10n.feedbackIssueTitle,
            subtitle: l10n.feedbackIssueSubtitle,
            onTap: () => _open(context, const FeedbackScreen(kind: FeedbackKind.issue)),
          ),
          AmansiMenuRow(
            icon: AmansiIcons.help,
            title: FeedbackStrings.of(context).title(FeedbackKind.improvement),
            subtitle: l10n.feedbackImprovementSubtitle,
            onTap: () => _open(context, const FeedbackScreen(kind: FeedbackKind.improvement)),
          ),
          AmansiMenuRow(
            icon: AmansiIcons.help,
            title: FeedbackStrings.of(context).title(FeedbackKind.review),
            subtitle: l10n.feedbackReviewSubtitle,
            onTap: () => _open(context, const FeedbackScreen(kind: FeedbackKind.review)),
          ),
        ],
      ),
    );
  }
}
