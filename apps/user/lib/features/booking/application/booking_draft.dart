import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import '../../../core/time/operating_time.dart';
import '../data/occasion.dart';
import '../data/slot_dto.dart';
import '../data/booking_dto.dart';
import '../data/new_booking_item.dart';
import '../data/booking_details.dart';
import '../data/new_booking_request.dart';
import 'draft_dish.dart';

class BookingDraft {
  BookingDraft({required this.contactPhone});

  factory BookingDraft.fromBooking(BookingDto booking) {
    final start = operatingTime(booking.startsAt);
    final draft = BookingDraft(contactPhone: localDigitsOf(booking.contactPhone))
      ..date = DateTime(start.year, start.month, start.day)
      ..slot = SlotDto(startsAt: booking.startsAt, available: true, remainingSeats: 0)
      ..partySize = booking.partySize
      ..occasion = booking.occasion
      ..note = booking.note ?? '';
    for (final item in booking.items) {
      draft._dishes.add(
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

  static const maxPartySize = 20;
  static const maxDaysAhead = 60;
  static const maxNoteLength = 500;
  static const maxReasonLength = 200;

  DateTime? date;
  SlotDto? slot;
  int partySize = 2;
  Occasion occasion = Occasion.dinner;
  String note = '';
  String contactPhone;
  final List<DraftDish> _dishes = [];
  bool _slotNeedsCheck = false;
  bool _slotWasDropped = false;

  bool get slotNeedsCheck => _slotNeedsCheck;

  bool get slotWasDropped => _slotWasDropped;

  List<DraftDish> get dishes => List.unmodifiable(_dishes);

  bool get hasAvailableSlot => slot != null && slot!.available;

  bool get isReady => date != null && hasAvailableSlot && !_slotNeedsCheck && isValidLocalPhoneDigits(contactPhone);

  MoneyDto? get estimatedTotal =>
      _dishes.isEmpty ? null : _dishes.map((dish) => dish.lineTotal).reduce((sum, line) => sum + line);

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

  void addDish(DraftDish dish) {
    final index = _dishes.indexWhere(dish.sameChoiceAs);
    if (index == -1) {
      _dishes.add(dish.withQuantity(dish.quantity));
    } else {
      _dishes[index] = _dishes[index].withQuantity(_dishes[index].quantity + dish.quantity);
    }
  }

  void removeDish(int index) => _dishes.removeAt(index);

  NewBookingRequest toRequest(String locationId) => NewBookingRequest(locationId: locationId, details: toDetails());

  BookingDetails toDetails() {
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
      items: _dishes
          .map((dish) => NewBookingItem(productId: dish.productId, optionIds: dish.optionIds, quantity: dish.quantity))
          .toList(),
    );
  }
}
