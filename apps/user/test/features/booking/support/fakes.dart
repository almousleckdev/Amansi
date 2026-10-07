import 'package:user_app/core/money/money_dto.dart';
import 'package:user_app/features/booking/data/occasion.dart';
import 'package:user_app/features/booking/data/booking_status.dart';
import 'package:user_app/features/booking/data/slot_dto.dart';
import 'package:user_app/features/booking/data/booking_item_dto.dart';
import 'package:user_app/features/booking/data/booking_dto.dart';
import 'package:user_app/features/booking/data/booking_repository.dart';
import 'package:user_app/features/booking/data/booking_details.dart';
import 'package:user_app/features/booking/data/new_booking_request.dart';

SlotDto buildSlot({int hour = 19, bool available = true}) => SlotDto(
      startsAt: DateTime.utc(2026, 10, 10, hour),
      available: available,
      remainingSeats: available ? 10 : 0,
    );

BookingDto buildBooking({
  String id = 'b-1',
  BookingStatus status = BookingStatus.pending,
  String? reason,
  DateTime? startsAt,
  int partySize = 4,
  Occasion occasion = Occasion.birthday,
  String? note,
  List<BookingItemDto> items = const [],
}) =>
    BookingDto(
      id: id,
      locationId: 'loc-1',
      locationName: 'ACI 2000',
      businessDisplayName: 'Chez Fatou',
      startsAt: startsAt ?? DateTime.now().toUtc().add(const Duration(days: 5)),
      partySize: partySize,
      occasion: occasion,
      note: note,
      contactPhone: '+22370000001',
      status: status,
      reason: reason,
      items: items,
      estimatedTotal: items.isEmpty
          ? const MoneyDto(amountMinorUnits: 0, currency: 'XOF')
          : items.map((item) => item.lineTotal).reduce((sum, line) => sum + line),
      createdAt: DateTime.now().toUtc(),
    );

class FakeBookingRepository implements BookingRepository {
  List<SlotDto> slots = [buildSlot(hour: 12), buildSlot(hour: 19), buildSlot(hour: 20, available: false)];
  List<SlotDto> Function(int partySize)? slotsForParty;
  List<BookingDto> bookings = [];
  Exception? createError;
  Exception? reviseError;
  Exception? cancelError;
  final List<NewBookingRequest> created = [];
  final Map<String, BookingDetails> revised = {};
  final List<int> requestedPartySizes = [];
  final List<String?> requestedExclusions = [];
  final Map<String, String> cancelled = {};
  final List<String> deleted = [];
  Exception? deleteError;

  @override
  Future<List<SlotDto>> fetchSlots(
    String locationId,
    DateTime day,
    int partySize, {
    String? excludingBookingId,
  }) async {
    requestedPartySizes.add(partySize);
    requestedExclusions.add(excludingBookingId);
    return slotsForParty?.call(partySize) ?? slots;
  }

  @override
  Future<BookingDto> create(NewBookingRequest request) async {
    if (createError != null) throw createError!;
    created.add(request);
    return buildBooking();
  }

  @override
  Future<List<BookingDto>> list(String locationId) async => bookings;

  @override
  Future<void> delete(String bookingId) async {
    if (deleteError != null) throw deleteError!;
    deleted.add(bookingId);
    bookings = bookings.where((booking) => booking.id != bookingId).toList();
  }

  @override
  Future<BookingDto> revise(String bookingId, BookingDetails details) async {
    if (reviseError != null) throw reviseError!;
    revised[bookingId] = details;
    return buildBooking(id: bookingId);
  }

  @override
  Future<BookingDto> cancel(String bookingId, String reason) async {
    if (cancelError != null) throw cancelError!;
    cancelled[bookingId] = reason;
    bookings = bookings.where((booking) => booking.id != bookingId).toList();
    return buildBooking(id: bookingId, status: BookingStatus.cancelled);
  }
}
