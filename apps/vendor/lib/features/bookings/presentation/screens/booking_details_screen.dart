import 'dart:async';

import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/link_opener_provider.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/highlighted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../widgets/booking_actions.dart';
import '../widgets/booking_dishes_card.dart';

class BookingDetailsScreen extends ConsumerWidget {
  const BookingDetailsScreen({super.key, required this.booking});

  final BookingDto booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final canAnswer = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.bookingUpdate) ?? false),
    );
    final sections = [
      AmansiSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingSummary(booking: booking, showDishes: false),
            if (booking.note case final note?) HighlightedNote(note: note),
          ],
        ),
      ),
      AmansiSectionCard(
        child: AmansiDetailRow(
          icon: AmansiIcons.phone,
          label: l10n.callCustomerAction,
          value: booking.contactPhone,
          trailing: const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
          onTap: () =>
              unawaited(openLinkOrExplain(context, ref.read(linkOpenerProvider), phoneUri(booking.contactPhone))),
        ),
      ),
      if (booking.items.isNotEmpty) BookingDishesCard(booking: booking),
      AmansiSectionCard(
        child: Column(
          children: [
            AmansiFactRow(label: l10n.restaurantTabLabel, value: booking.locationName),
            AmansiFactRow(label: l10n.bookingReceivedFact, value: amansiMomentLabel(context, booking.createdAt, now)),
          ],
        ),
      ),
    ];
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.bookingTitle),
      body: ListView.separated(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        itemCount: sections.length,
        separatorBuilder: (_, _) => const SizedBox(height: AmansiSpacing.m),
        itemBuilder: (_, index) => sections[index],
      ),
      bottomNavigationBar: canAnswer && booking.isOpenAt(now)
          ? BottomActionBar(
              child: BookingActions(booking: booking, onDone: () => Navigator.of(context).pop()),
            )
          : null,
    );
  }
}
