import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';

import '../data/new_party_request.dart';
import 'chosen_extras.dart';

class PartyDraft {
  PartyDraft({required this.day, required this.guests, this.occasion = Occasion.birthday, this.contactPhone = ''});

  static const soonestDays = 2;
  static const farthestDays = 180;

  DateTime day;
  DateTime? startsAt;
  int guests;
  Occasion occasion;
  String message = '';
  String contactPhone;
  final extras = ChosenExtras();

  bool get isReady => startsAt != null && isValidLocalPhoneDigits(contactPhone);

  void changeDay(DateTime wanted) {
    day = wanted;
    startsAt = null;
  }

  NewPartyRequest toRequest(String locationId, DateTime today) => NewPartyRequest(
    locationId: locationId,
    startsAt: startsAt!,
    partySize: guests,
    occasion: occasion,
    message: message.trim().isEmpty ? null : message.trim(),
    contactPhone: toE164(contactPhone),
    extraIds: extras.idsFor(day, today),
  );
}
