import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../restaurant/application/dish_selection.dart';
import '../../restaurant/application/draft_dish.dart';
import '../../restaurant/application/past_dishes.dart';
import '../data/booking_details.dart';
import '../data/new_booking_item.dart';
import '../data/new_booking_request.dart';
import 'chosen_extras.dart';

class BookingDraft {
  BookingDraft({this.contactPhone = ''});

  factory BookingDraft.fromBooking(BookingDto booking) {
    final draft = BookingDraft(contactPhone: localDigitsOf(booking.contactPhone))
      ..date = operatingDay(booking.startsAt)
      ..slot = SlotDto(startsAt: booking.startsAt, available: true, remainingSeats: 0)
      ..partySize = booking.partySize
      ..occasion = booking.occasion
      ..note = booking.note ?? ''
      ..extras = ChosenExtras.ofBooking(booking);
    for (final item in booking.items) {
      draft.dishes.add(
        DraftDish(
          productId: item.productId,
          productName: item.productName,
          optionIds: item.optionIds,
          optionNames: item.optionNames,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
        ),
      );
    }
    return draft;
  }

  factory BookingDraft.at(DateTime startsAt, int partySize) => BookingDraft()
    ..date = operatingDay(startsAt)
    ..slot = SlotDto(startsAt: startsAt, available: true, remainingSeats: 0)
    ..partySize = partySize;

  factory BookingDraft.again(PastDishes past, {required int partySize, Occasion occasion = Occasion.dinner}) =>
      BookingDraft()
        ..partySize = partySize.clamp(1, maxPartySize)
        ..occasion = occasion
        ..dishes = DishSelection(past.available)
        ..missingDishes = past.missing;

  static const maxPartySize = 20;
  static const maxNoteLength = 500;
  static const maxReasonLength = 200;

  DateTime? date;
  SlotDto? slot;
  int partySize = 2;
  Occasion occasion = Occasion.dinner;
  String note = '';
  String contactPhone;
  DishSelection dishes = DishSelection();
  List<String> missingDishes = const [];
  ChosenExtras extras = ChosenExtras();
  bool _slotNeedsCheck = false;
  bool _slotWasDropped = false;

  bool get slotNeedsCheck => _slotNeedsCheck;

  bool get slotWasDropped => _slotWasDropped;

  bool get hasAvailableSlot => slot != null && slot!.available;

  bool get isReady => date != null && hasAvailableSlot && !_slotNeedsCheck && isValidLocalPhoneDigits(contactPhone);

  void changeDate(DateTime day) {
    date = day;
    slot = null;
    _slotNeedsCheck = false;
    _slotWasDropped = false;
  }

  void chooseSlot(SlotDto chosen) {
    slot = chosen;
    _slotNeedsCheck = false;
    _slotWasDropped = false;
  }

  void changePartySize(int guests) {
    final clamped = guests.clamp(1, maxPartySize);
    if (clamped == partySize) return;
    partySize = clamped;
    _slotWasDropped = false;
    _slotNeedsCheck = slot != null;
  }

  void skipSlotCheck() => _slotNeedsCheck = false;

  void confirmSlotAgainst(List<SlotDto> slotsForCurrentGuests) {
    final chosen = slot;
    if (chosen == null || !_slotNeedsCheck) return;
    _slotNeedsCheck = false;
    final stillOpen = slotsForCurrentGuests.where(
      (offered) => offered.startsAt == chosen.startsAt && offered.available,
    );
    if (stillOpen.isEmpty) {
      slot = null;
      _slotWasDropped = true;
    } else {
      slot = stillOpen.first;
    }
  }

  NewBookingRequest toRequest(String locationId, DateTime today) =>
      NewBookingRequest(locationId: locationId, details: toDetails(today));

  BookingDetails toDetails(DateTime today) {
    if (!isReady) {
      throw StateError('the booking is not ready to be sent');
    }
    return BookingDetails(
      date: formatOperatingDate(date!),
      time: formatOperatingTime(slot!.startsAt),
      partySize: partySize,
      occasion: occasion,
      note: note.trim().isEmpty ? null : note.trim(),
      contactPhone: toE164(contactPhone),
      items: dishes.lines
          .map((dish) => NewBookingItem(productId: dish.productId, optionIds: dish.optionIds, quantity: dish.quantity))
          .toList(),
      extraIds: extras.idsFor(date!, today),
    );
  }
}
