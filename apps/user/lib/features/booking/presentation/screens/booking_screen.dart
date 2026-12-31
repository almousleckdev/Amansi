import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../../restaurant/presentation/providers/restaurant_menu_provider.dart';
import '../providers/booking_providers.dart';
import '../widgets/booking_actions.dart';
import '../widgets/booking_card.dart';

class BookingScreen extends ConsumerWidget {
  const BookingScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.watch(customerProfileProvider);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.bookingScreenTitle),
      body: ref
          .watch(bookingProvider(bookingId))
          .whenKeepingData(
            loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
            error: (error, _) =>
                ErrorRetryView(error: error, onRetry: () => ref.invalidate(bookingProvider(bookingId))),
            data: (booking) {
              final actions = BookingActions(context, ref, locationId: booking.locationId);
              final menu = ref.watch(restaurantMenuProvider(booking.locationId)).valueOrNull;
              return AmansiRefreshableList(
                onRefresh: () => refreshOrExplain(context, () => ref.refresh(bookingProvider(bookingId).future)),
                padding: const EdgeInsets.all(AmansiSpacing.m),
                children: [
                  Text(
                    booking.businessDisplayName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
                  ),
                  Text(booking.locationName, style: const TextStyle(color: AmansiColors.textMuted)),
                  const SizedBox(height: AmansiSpacing.m),
                  BookingCard(
                    booking: booking,
                    now: DateTime.now(),
                    onConfirm: () => actions.confirm(booking),
                    onChange: menu == null ? null : () => actions.openForm(menu, existing: booking),
                    onCancel: () => actions.cancel(booking),
                    onDelete: () async {
                      if (await actions.delete(booking) && context.mounted) Navigator.of(context).pop();
                    },
                  ),
                ],
              );
            },
          ),
    );
  }
}
