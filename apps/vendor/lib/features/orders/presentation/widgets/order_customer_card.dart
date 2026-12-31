import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/link_opener_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_order.dart';
import 'message_customer_button.dart';

class OrderCustomerCard extends ConsumerWidget {
  const OrderCustomerCard({super.key, required this.order});

  final VendorOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final customer = order.customer;
    final recipient = order.recipient;
    final recipientName = recipient.name;
    final phone = order.status.isOpen ? recipient.phone : null;
    return AmansiSectionCard(
      child: Column(
        children: [
          Row(
            children: [
              AmansiAvatar(imageUrl: customer?.avatarUrl, size: 48, backgroundColor: AmansiColors.surfaceMuted),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer?.name ?? l10n.unknownCustomer,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    if (recipientName != null && recipientName != customer?.name)
                      Text(
                        l10n.orderForRecipient(recipientName),
                        style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                      ),
                  ],
                ),
              ),
              if (order.status.isOpen) ...[
                const SizedBox(width: AmansiSpacing.s),
                MessageCustomerButton(orderId: order.id),
              ],
              if (phone != null) ...[
                const SizedBox(width: AmansiSpacing.s),
                AmansiContactButton(
                  icon: AmansiIcons.phone,
                  label: l10n.callCustomerAction,
                  onPressed: () => unawaited(openLinkOrExplain(context, ref.read(linkOpenerProvider), phoneUri(phone))),
                ),
              ],
            ],
          ),
          const AmansiDivider(spacing: AmansiSpacing.l),
          AmansiDetailRow(
            icon: AmansiIcons.place,
            label: recipient.label ?? l10n.deliveryAddressLabel,
            value: recipient.address,
          ),
        ],
      ),
    );
  }
}
