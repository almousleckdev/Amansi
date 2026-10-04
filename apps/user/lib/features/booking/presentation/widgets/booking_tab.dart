import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../booking_error_message.dart';
import '../providers/booking_providers.dart';
import 'booking_card.dart';
import 'booking_form.dart';

class BookingTab extends ConsumerWidget {
  const BookingTab({super.key, required this.locationId, required this.menu});

  final String locationId;
  final RestaurantMenuDto menu;

  Future<void> _cancel(BuildContext context, WidgetRef ref, String bookingId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.bookingCancelTitle,
      content: l10n.bookingCancelMessage,
      confirmText: l10n.bookingCancelAction,
      cancelText: l10n.bookingKeepAction,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(bookingRepositoryProvider).cancel(bookingId);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      await showAmansiConfirmationDialog(
        context: context,
        title: l10n.bookingCancelTitle,
        content: describeBookingError(context, error),
        confirmText: l10n.bookingDoneAction,
        cancelText: l10n.bookingKeepAction,
      );
    }
    ref.invalidate(locationBookingsProvider(locationId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (!menu.location.acceptsBookings) {
      return Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Center(
          child: Text(
            l10n.bookingNotAcceptingMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AmansiColors.textMuted),
          ),
        ),
      );
    }
    final bookings = ref.watch(locationBookingsProvider(locationId));
    final profile = ref.watch(customerProfileProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bookings.when(
            loading: () => const ShimmerCard(),
            error: (error, _) => ErrorRetryView(
              error: error,
              onRetry: () => ref.invalidate(locationBookingsProvider(locationId)),
            ),
            data: (items) => items.isEmpty
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.myBookingsTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                      const SizedBox(height: AmansiSpacing.s),
                      for (final booking in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
                          child: BookingCard(
                            booking: booking,
                            now: DateTime.now(),
                            onCancel: () => _cancel(context, ref, booking.id),
                          ),
                        ),
                      const SizedBox(height: AmansiSpacing.m),
                    ],
                  ),
          ),
          profile.when(
            loading: () => const ShimmerCard(),
            error: (_, _) => _form(ref, ''),
            data: (customer) => _form(ref, _localDigits(customer.phoneNumber)),
          ),
          const SizedBox(height: AmansiSpacing.xl),
        ],
      ),
    );
  }

  Widget _form(WidgetRef ref, String phone) => BookingForm(
        locationId: locationId,
        menu: menu,
        initialPhone: phone,
        onSent: () => ref.invalidate(locationBookingsProvider(locationId)),
      );

  static String _localDigits(String? e164) {
    if (e164 == null || !e164.startsWith(maliCountryCode)) return '';
    return e164.substring(maliCountryCode.length);
  }
}
