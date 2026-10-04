import 'package:amansi_design_system/amansi_design_system.dart';
import '../../../core/money/money_dto.dart';
import '../../../core/time/operating_time.dart';
import '../data/booking_dtos.dart';
import '../../restaurant/application/item_selection.dart';
import '../data/new_booking_request.dart';

class DraftDish {
  const DraftDish({
    required this.productId,
    required this.productName,
    required this.optionIds,
    required this.optionNames,
    required this.quantity,
    required this.unitPrice,
  });

  factory DraftDish.fromSelection(ItemSelection selection) {
    final chosen = selection.product.optionGroups
        .expand((group) => group.options)
        .where((option) => selection.isSelected(option.id));
    return DraftDish(
      productId: selection.product.id,
      productName: selection.product.name,
      optionIds: chosen.map((option) => option.id).toList(),
      optionNames: chosen.map((option) => option.name).toList(),
      quantity: selection.quantity,
      unitPrice: selection.unitPrice,
    );
  }

  static const maxQuantity = 20;

  final String productId;
  final String productName;
  final List<String> optionIds;
  final List<String> optionNames;
  final int quantity;
  final MoneyDto unitPrice;

  MoneyDto get lineTotal => unitPrice * quantity;

  bool sameChoiceAs(DraftDish other) =>
      productId == other.productId && _sameOptions(optionIds, other.optionIds);

  DraftDish withQuantity(int newQuantity) => DraftDish(
        productId: productId,
        productName: productName,
        optionIds: optionIds,
        optionNames: optionNames,
        quantity: newQuantity.clamp(1, maxQuantity),
        unitPrice: unitPrice,
      );

  static bool _sameOptions(List<String> a, List<String> b) =>
      a.length == b.length && a.toSet().containsAll(b);
}

class BookingDraft {
  BookingDraft({required this.contactPhone});

  factory BookingDraft.fromBooking(BookingDto booking) {
    final start = operatingTime(booking.startsAt);
    final draft = BookingDraft(contactPhone: localDigits(booking.contactPhone))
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

  static String localDigits(String? e164) =>
      e164 != null && e164.startsWith(maliCountryCode) ? e164.substring(maliCountryCode.length) : '';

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

  List<DraftDish> get dishes => List.unmodifiable(_dishes);

  bool get hasAvailableSlot => slot != null && slot!.available;

  bool get isReady => date != null && hasAvailableSlot && isValidLocalPhoneDigits(contactPhone);

  MoneyDto? get estimatedTotal => _dishes.isEmpty
      ? null
      : _dishes.map((dish) => dish.lineTotal).reduce((sum, line) => sum + line);

  void changeDate(DateTime day) {
    date = day;
    slot = null;
  }

  void chooseSlot(SlotDto chosen) => slot = chosen;

  void changePartySize(int guests) {
    partySize = guests.clamp(1, maxPartySize);
    slot = null;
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
