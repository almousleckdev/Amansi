import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/order_progress/current_bookings_provider.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../../restaurant/application/past_dish.dart';
import '../../../restaurant/application/past_dishes.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../../../restaurant/presentation/actions/explain_chat_failure.dart';
import '../../../restaurant/presentation/providers/restaurant_menu_provider.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../../application/booking_draft.dart';
import '../booking_error_message.dart';
import '../providers/booking_providers.dart';
import '../providers/table_watches_provider.dart';
import '../screens/booking_form_screen.dart';
import '../screens/booking_screen.dart';
import 'cancel_booking_sheet.dart';

class BookingActions {
  const BookingActions(this.context, this.ref, {required this.locationId});

  final BuildContext context;
  final WidgetRef ref;
  final String locationId;

  Future<bool> openForm(RestaurantMenuDto menu, {required BookingDraft draft, BookingDto? existing}) async {
    if (!await requireSignIn(context, ref)) return false;
    if (!context.mounted) return false;
    if (draft.contactPhone.isEmpty) {
      draft.contactPhone = localDigitsOf(ref.read(customerProfileProvider).valueOrNull?.phoneNumber);
    }
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BookingFormScreen(locationId: locationId, menu: menu, draft: draft, existing: existing),
      ),
    );
    if (saved != true || !context.mounted) return false;
    _refresh();
    final l10n = AppLocalizations.of(context);
    showAmansiMessage(
      context,
      existing == null ? l10n.bookingSentMessage : l10n.bookingChangesSentMessage,
      tone: AmansiMessageTone.success,
    );
    return true;
  }

  Future<void> openPrefilled(BookingDraft Function(RestaurantMenuDto menu) prefill) async {
    final RestaurantMenuDto menu;
    final kept = ref.listenManual(restaurantMenuProvider(locationId), (_, _) {});
    try {
      menu = await ref.read(restaurantMenuProvider(locationId).future);
    } on ApiException catch (error) {
      if (context.mounted) {
        showAmansiMessage(context, describeBookingError(context, error), tone: AmansiMessageTone.error);
      }
      return;
    } finally {
      kept.close();
    }
    if (!context.mounted) return;
    if (!menu.location.acceptsBookings) {
      showAmansiMessage(context, BookingStrings.of(context).notTakingBookings, tone: AmansiMessageTone.warning);
      return;
    }
    await openForm(menu, draft: prefill(menu));
  }

  Future<void> bookAgain(List<PastDish> dishes, {required int partySize, Occasion occasion = Occasion.dinner}) =>
      openPrefilled(
        (menu) => BookingDraft.again(PastDishes.onTodaysMenu(dishes, menu), partySize: partySize, occasion: occasion),
      );

  Future<void> open(BookingDto booking) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingScreen(bookingId: booking.id)));

  Future<void> openChat(BookingDto booking) async {
    final failure = await ChatNavigation.openBooking(context, ref, bookingId: booking.id);
    if (context.mounted) explainChatFailure(context, failure);
  }

  Future<void> confirm(BookingDto booking) => _change(
    () => ref.read(bookingRepositoryProvider).confirm(booking.id),
    done: AppLocalizations.of(context).bookingComingConfirmed,
  );

  Future<void> cancel(BookingDto booking) async {
    final reason = await showCancelBookingSheet(context);
    if (reason == null || !context.mounted) return;
    await _change(
      () => ref.read(bookingRepositoryProvider).cancel(booking.id, reason),
      done: AppLocalizations.of(context).bookingCancelledMessage,
    );
  }

  Future<bool> delete(BookingDto booking) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.bookingDeleteTitle,
      content: l10n.bookingDeleteMessage,
      confirmText: l10n.bookingDeleteAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return false;
    return _change(() => ref.read(bookingRepositoryProvider).delete(booking.id), done: l10n.bookingDeletedMessage);
  }

  Future<bool> _change(Future<void> Function() change, {required String done}) async {
    var changed = false;
    try {
      await change();
      changed = true;
      if (context.mounted) showAmansiMessage(context, done, tone: AmansiMessageTone.success);
    } on ApiException catch (error) {
      if (context.mounted) {
        showAmansiMessage(context, describeBookingError(context, error), tone: AmansiMessageTone.error);
      }
    }
    if (context.mounted) _refresh();
    return changed;
  }

  void _refresh() {
    ref.invalidate(locationBookingsProvider(locationId));
    ref.invalidate(myBookingsProvider);
    ref.invalidate(bookingProvider);
    ref.invalidate(currentBookingsProvider);
    ref.invalidate(tableWatchesProvider);
  }
}
