import '../../../user_auth/presentation/guest/require_sign_in.dart';
import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../booking_error_message.dart';
import '../providers/booking_providers.dart';
import '../screens/booking_form_screen.dart';
import 'booking_card.dart';
import 'booking_hero_card.dart';
import 'cancel_booking_sheet.dart';

class BookingTab extends ConsumerWidget {
  const BookingTab({super.key, required this.locationId, required this.menu});

  final String locationId;
  final RestaurantMenuDto menu;

  Future<void> _openForm(BuildContext context, WidgetRef ref, {BookingDto? existing}) async {
    if (!await requireSignIn(context, ref)) return;
    if (!context.mounted) return;
    final phone = localDigitsOf(ref.read(customerProfileProvider).valueOrNull?.phoneNumber);
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BookingFormScreen(locationId: locationId, menu: menu, initialPhone: phone, existing: existing),
      ),
    );
    if (saved != true || !context.mounted) return;
    ref.invalidate(locationBookingsProvider(locationId));
    final l10n = AppLocalizations.of(context);
    showAmansiMessage(
      context,
      existing == null ? l10n.bookingSentMessage : l10n.bookingChangesSentMessage,
      tone: AmansiMessageTone.success,
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, BookingDto booking) async {
    final reason = await showCancelBookingSheet(context);
    if (reason == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(bookingRepositoryProvider).cancel(booking.id, reason);
      if (context.mounted) showAmansiMessage(context, l10n.bookingCancelledMessage, tone: AmansiMessageTone.success);
    } on ApiException catch (error) {
      if (context.mounted) {
        showAmansiMessage(context, describeBookingError(context, error), tone: AmansiMessageTone.error);
      }
    }
    ref.invalidate(locationBookingsProvider(locationId));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, BookingDto booking) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.bookingDeleteTitle,
      content: l10n.bookingDeleteMessage,
      confirmText: l10n.bookingDeleteAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(bookingRepositoryProvider).delete(booking.id);
      if (context.mounted) showAmansiMessage(context, l10n.bookingDeletedMessage, tone: AmansiMessageTone.success);
    } on ApiException catch (error) {
      if (context.mounted) {
        showAmansiMessage(context, describeBookingError(context, error), tone: AmansiMessageTone.error);
      }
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
    ref.watch(customerProfileProvider);
    final now = DateTime.now();

    return Padding(
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, 0, AmansiSpacing.m, AmansiSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookingHeroCard(onBook: () => _openForm(context, ref)),
          const SizedBox(height: AmansiSpacing.l),
          bookings.when(
            loading: () => const ShimmerCard(),
            error: (error, _) =>
                ErrorRetryView(error: error, onRetry: () => ref.invalidate(locationBookingsProvider(locationId))),
            data: (items) {
              final upcoming = items.where((booking) => booking.status.isOpen && booking.startsAt.isAfter(now));
              final past = items.where((booking) => !(booking.status.isOpen && booking.startsAt.isAfter(now)));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _group(context, ref, l10n.bookingUpcomingTitle, upcoming.toList(), now),
                  _group(context, ref, l10n.bookingPastTitle, past.toList(), now),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _group(BuildContext context, WidgetRef ref, String title, List<BookingDto> items, DateTime now) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: AmansiSpacing.s),
          for (final booking in items)
            Padding(
              padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
              child: BookingCard(
                booking: booking,
                now: now,
                onChange: () => _openForm(context, ref, existing: booking),
                onCancel: () => _cancel(context, ref, booking),
                onDelete: () => _delete(context, ref, booking),
              ),
            ),
        ],
      ),
    );
  }
}
