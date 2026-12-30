import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/delivery_dto.dart';
import 'delivery_action_label.dart';
import 'delivery_party_row.dart';
import 'delivery_step_index.dart';
import 'delivery_stepper.dart';

class DeliveryDetailsSheet extends StatelessWidget {
  const DeliveryDetailsSheet({
    super.key,
    required this.delivery,
    required this.busy,
    required this.onPrimaryAction,
    required this.onGiveUp,
    required this.onReportProblem,
    required this.onCallRestaurant,
    required this.onCallCustomer,
    required this.controller,
    this.onConfirmWithProof,
    this.onChatRestaurant,
    this.onChatCustomer,
    this.restaurantUnread = 0,
    this.customerUnread = 0,
  });

  static const _handleWidth = 40.0;
  static const _actionToGiveUpGap = 28.0;

  final DeliveryDto delivery;
  final bool busy;
  final VoidCallback onPrimaryAction;
  final VoidCallback? onConfirmWithProof;
  final VoidCallback onGiveUp;
  final VoidCallback onReportProblem;
  final VoidCallback? onCallRestaurant;
  final VoidCallback? onCallCustomer;
  final VoidCallback? onChatRestaurant;
  final VoidCallback? onChatCustomer;
  final int restaurantUnread;
  final int customerUnread;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final note = delivery.dropoff.note;
    final headsToCustomer = delivery.status.hasBeenPickedUp;
    final restaurant = DeliveryPartyRow(
      icon: AmansiIcons.restaurant,
      imageUrl: delivery.restaurantLogoUrl,
      role: l10n.restaurantLabel,
      name: delivery.pickup.name,
      leg: headsToCustomer ? null : delivery.remaining,
      onCall: onCallRestaurant,
      onChat: onChatRestaurant,
      unreadCount: restaurantUnread,
    );
    final customer = DeliveryPartyRow(
      icon: AmansiIcons.profile,
      imageUrl: delivery.customerPhotoUrl,
      showContact: headsToCustomer,
      role: l10n.clientLabel,
      name: delivery.dropoff.recipientName ?? delivery.dropoff.landmark,
      leg: headsToCustomer ? delivery.remaining : delivery.delivery,
      onCall: onCallCustomer,
      onChat: onChatCustomer,
      unreadCount: customerUnread,
    );
    final (currentParty, otherParty) = headsToCustomer ? (customer, restaurant) : (restaurant, customer);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Color(0x26000000), blurRadius: 16)],
      ),
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.xl),
        children: [
          Center(
            child: Container(
              width: _handleWidth,
              height: 4,
              decoration: BoxDecoration(color: AmansiColors.shimmerBase, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          DeliveryStepper(currentStep: deliveryStepIndex(delivery.status)),
          const SizedBox(height: AmansiSpacing.m),
          currentParty,
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(
            label: deliveryActionLabel(l10n, delivery.status),
            pill: true,
            backgroundColor: AmansiColors.accent,
            foregroundColor: AmansiColors.textPrimary,
            loading: busy,
            onPressed: onPrimaryAction,
          ),
          if (onConfirmWithProof != null) ...[
            const SizedBox(height: AmansiSpacing.s),
            AmansiButton(label: l10n.arrivalProofAction, pill: true, secondary: true, onPressed: onConfirmWithProof),
          ],
          if (note != null) ...[
            const SizedBox(height: AmansiSpacing.m),
            Text(
              l10n.deliveryInstructionsTitle,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
            ),
            const SizedBox(height: AmansiSpacing.xs),
            Text(note, style: const TextStyle(color: AmansiColors.textMuted)),
          ],
          const AmansiDivider(spacing: AmansiSpacing.m),
          otherParty,
          const SizedBox(height: AmansiSpacing.l),
          Center(
            child: AmansiTextButton(label: l10n.reportProblemAction, onPressed: onReportProblem),
          ),
          if (delivery.status.canBeGivenUp) ...[
            const SizedBox(height: _actionToGiveUpGap),
            Center(
              child: AmansiTextButton(
                label: l10n.giveUpDeliveryAction,
                color: AmansiColors.danger,
                onPressed: onGiveUp,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
