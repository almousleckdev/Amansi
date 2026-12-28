import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/data/browsing_source.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../addresses/presentation/recipient_gender_label.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';

class CartAddressCard extends ConsumerWidget {
  const CartAddressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final address = ref.watch(selectedAddressProvider).valueOrNull;
    final farAway = ref.watch(browsingLocationProvider).valueOrNull?.source == BrowsingSource.device;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiTappable(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AddressListScreen())),
            child: address == null
                ? Row(
                    children: [
                      const AmansiIcon(AmansiIcons.add, color: AmansiColors.primary, size: 22),
                      const SizedBox(width: AmansiSpacing.s),
                      Expanded(
                        child: Text(
                          l10n.cartAddDeliveryAddress,
                          style: const TextStyle(
                            color: AmansiColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              address.fullAddress,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${recipientDisplayName(l10n, address.recipientName, address.recipientGender)}   '
                              '${maskedLocalDigits(address.recipientPhone)}',
                              style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.textMuted, size: 20),
                    ],
                  ),
          ),
          if (address != null && farAway) ...[
            const SizedBox(height: AmansiSpacing.s),
            Text(
              l10n.cartAddressFarAway,
              style: const TextStyle(color: AmansiColors.danger, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: AmansiSpacing.m - 4),
          Text(l10n.cartDeliverNow, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(l10n.cartDeliverNowHint, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}
