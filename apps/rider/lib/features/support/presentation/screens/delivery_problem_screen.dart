import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/menu_row.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/support_category.dart';
import 'emergency_screen.dart';
import 'report_issue_screen.dart';

class DeliveryProblemScreen extends StatelessWidget {
  const DeliveryProblemScreen({
    super.key,
    required this.deliveryId,
    required this.hasBeenPickedUp,
    required this.onContactSupport,
  });

  final String deliveryId;
  final bool hasBeenPickedUp;
  final VoidCallback onContactSupport;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Widget _report(
    BuildContext context, {
    required AmansiIconData icon,
    required String title,
    required String subtitle,
    required SupportCategory category,
  }) {
    return MenuRow(
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: () => _open(
        context,
        ReportIssueScreen(category: category, deliveryId: deliveryId, title: title, titleInMessage: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RiderPage(
      title: l10n.problemMenuTitle,
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
        children: [
          if (hasBeenPickedUp) ...[
            _report(
              context,
              icon: AmansiIcons.phone,
              title: l10n.problemCustomerUnreachable,
              subtitle: l10n.problemCallFirst,
              category: SupportCategory.customerIssue,
            ),
            _report(
              context,
              icon: AmansiIcons.locationOff,
              title: l10n.problemWrongAddress,
              subtitle: l10n.problemCallFirst,
              category: SupportCategory.deliveryIssue,
            ),
            _report(
              context,
              icon: AmansiIcons.blocked,
              title: l10n.problemNoAccess,
              subtitle: l10n.problemNoAccessHint,
              category: SupportCategory.deliveryIssue,
            ),
            _report(
              context,
              icon: AmansiIcons.deliveries,
              title: l10n.problemDamagedOrder,
              subtitle: l10n.problemDamagedOrderHint,
              category: SupportCategory.deliveryIssue,
            ),
          ] else
            _report(
              context,
              icon: AmansiIcons.restaurant,
              title: l10n.issueRestaurantTitle,
              subtitle: l10n.issueRestaurantSubtitle,
              category: SupportCategory.restaurantIssue,
            ),
          MenuRow(
            icon: AmansiIcons.warning,
            title: l10n.accidentTitle,
            subtitle: l10n.accidentSubtitle,
            destructive: true,
            onTap: () => _open(context, const EmergencyScreen()),
          ),
          MenuRow(icon: AmansiIcons.support, title: l10n.contactSupportTitle, onTap: onContactSupport),
        ],
      ),
    );
  }
}
