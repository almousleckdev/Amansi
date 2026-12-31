import 'dart:async';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import '../../../../core/providers/link_opener_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_booking.dart';

class BookingClientCard extends ConsumerWidget {
  const BookingClientCard({super.key, required this.entry});

  final VendorBooking entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final phone = entry.booking.contactPhone;
    final erased = entry.detailsErased;
    return AmansiSectionCard(
      child: AmansiTappable(
        onTap: erased
            ? null
            : () => unawaited(openLinkOrExplain(context, ref.read(linkOpenerProvider), phoneUri(phone))),
        child: Row(
          children: [
            AmansiAvatar(imageUrl: entry.client?.avatarUrl, size: 44, backgroundColor: AmansiColors.surfaceMuted),
            const SizedBox(width: AmansiSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.client?.name ?? l10n.unknownCustomer,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
                  ),
                  Text(
                    erased ? l10n.guestDetailsErased : phone,
                    style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                  ),
                ],
              ),
            ),
            if (!erased)
              Semantics(
                label: l10n.callCustomerAction,
                child: const AmansiIcon(AmansiIcons.phone, color: AmansiColors.primary),
              ),
          ],
        ),
      ),
    );
  }
}
