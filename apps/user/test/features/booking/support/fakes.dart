import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:user_app/features/booking/data/booking_arrival.dart';
import 'package:user_app/features/booking/data/booking_details.dart';
import 'package:user_app/features/booking/data/booking_repository.dart';
import 'package:user_app/features/booking/data/new_booking_request.dart';

SlotDto buildSlot({int hour = 19, bool available = true}) =>
    SlotDto(startsAt: DateTime.utc(2026, 10, 10, hour), available: available, remainingSeats: available ? 10 : 0);

BookingDto buildBooking({
  String id = 'b-1',
  BookingStatus status = BookingStatus.pending,
  String? reason,
  DateTime? startsAt,
  int partySize = 4,
  Occasion occasion = Occasion.birthday,
  String? note,
  bool confirmed = false,
  List<BookingItemDto> items = const [],
  List<BookingTable> tables = const [],
  DateTime? tableChangedAt,
}) => BookingDto(
  id: id,
  locationId: 'loc-1',
  locationName: 'ACI 2000',
  businessDisplayName: 'Chez Fatou',
  startsAt: startsAt ?? DateTime.now().toUtc().add(const Duration(days: 5)),
  endsAt: (startsAt ?? DateTime.now().toUtc().add(const Duration(days: 5))).add(const Duration(hours: 2)),
  tables: tables,
  tableChangedAt: tableChangedAt,
  partySize: partySize,
  occasion: occasion,
  note: note,
  contactPhone: '+22370000001',
  status: status,
  reason: reason,
  confirmedByCustomer: confirmed,
  items: items,
  estimatedTotal: items.isEmpty
      ? const MoneyDto(amountMinorUnits: 0, currency: 'XOF')
      : items.map((item) => item.lineTotal).reduce((sum, line) => sum + line),
  createdAt: DateTime.now().toUtc(),
);

BookingItemDto buildBookingItem({
  String name = 'Poulet braisé',
  int quantity = 1,
  int price = 2000,
  String? imageUrl,
}) => BookingItemDto(
  productId: name,
  productName: name,
  imageUrl: imageUrl,
  optionIds: const [],
  optionNames: const [],
  quantity: quantity,
  unitPrice: MoneyDto(amountMinorUnits: price, currency: 'XOF'),
  lineTotal: MoneyDto(amountMinorUnits: price * quantity, currency: 'XOF'),
);

class FakeBookingRepository implements BookingRepository {
  BookingArrival arrival = BookingArrival.notExpected;
  final List<String> scanned = [];

  @override
  Future<BookingArrival> arrive(String tableCode) async {
    scanned.add(tableCode);
    return arrival;
  }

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
  final List<({String? locationId, int page})> requestedPages = [];
  Exception? deleteError;
  Exception? listError;
  Exception? confirmError;

  @override
  Future<BookingDto> find(String bookingId) async => bookings.firstWhere((booking) => booking.id == bookingId);

  @override
  Future<BookingDto> confirm(String bookingId) async {
    if (confirmError != null) throw confirmError!;
    final confirmed = buildBooking(id: bookingId, status: BookingStatus.accepted, confirmed: true);
    bookings = [for (final booking in bookings) booking.id == bookingId ? confirmed : booking];
    return confirmed;
  }

  @override
  Future<List<SlotDto>> fetchSlots(String locationId, DateTime day, int partySize, {String? excludingBookingId}) async {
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
  Future<ApiPage<BookingDto>> page({String? locationId, int page = 0, int size = 20}) async {
    if (listError != null) throw listError!;
    requestedPages.add((locationId: locationId, page: page));
    return ApiPage(
      items: bookings.skip(page * size).take(size).toList(),
      page: page,
      size: size,
      total: bookings.length,
    );
  }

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
    final closed = buildBooking(id: bookingId, status: BookingStatus.cancelled, reason: reason);
    bookings = [for (final booking in bookings) booking.id == bookingId ? closed : booking];
    return closed;
  }
}
