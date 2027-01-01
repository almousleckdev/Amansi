import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../core/forms/form_draft.dart';
import '../data/guest_booking.dart';

class GuestBookingDraft extends FormDraft {
  GuestBookingDraft({required this._day}) {
    markSaved();
    name.addListener(notifyListeners);
    phone.addListener(notifyListeners);
  }

  static const longestName = 80;
  static const mostGuests = 100;
  static const _usualGuests = 2;

  final name = TextEditingController();
  final phone = TextEditingController();
  DateTime _day;
  int _guests = _usualGuests;
  DateTime? _startsAt;
  List<BookingTable>? _tables;

  DateTime get day => _day;

  int get guests => _guests;

  DateTime? get startsAt => _startsAt;

  List<BookingTable>? get tables => _tables;

  bool get phoneIsWrong => phone.text.isNotEmpty && !isValidMaliPhoneDigits(phone.text);

  @override
  List<Object?> get content => [name.text.trim(), phone.text, _day, _guests, _startsAt, ...?_tables?.map((t) => t.id)];

  @override
  bool get isComplete => name.text.trim().isNotEmpty && isValidMaliPhoneDigits(phone.text) && _startsAt != null;

  void changeDay(DateTime day) {
    _day = day;
    _startsAt = null;
    _tables = null;
    notifyListeners();
  }

  void changeGuests(int guests) {
    _guests = guests;
    _tables = null;
    notifyListeners();
  }

  void chooseTime(DateTime startsAt) {
    _startsAt = startsAt;
    _tables = null;
    notifyListeners();
  }

  void chooseTables(List<BookingTable> tables) {
    _tables = tables;
    notifyListeners();
  }

  GuestBooking booking({required String requestId, required String locationId}) => GuestBooking(
    requestId: requestId,
    locationId: locationId,
    startsAt: _startsAt!,
    guests: _guests,
    name: name.text.trim(),
    phone: toE164(phone.text),
    tableIds: _tables?.map((table) => table.id).toList(),
  );

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }
}
