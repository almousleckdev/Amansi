import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter/widgets.dart';

import '../../../core/forms/form_draft.dart';
import '../data/party_offer.dart';

class PartyOfferDraft extends FormDraft {
  PartyOfferDraft(PartyRequest party)
    : _startsAt = party.startsAt,
      _wholeAddress = party.proposal?.wholeAddress ?? false,
      _tables = party.proposal?.tables,
      included = TextEditingController(text: party.proposal?.included),
      price = TextEditingController(text: party.proposal?.pricePerPerson?.amountMinorUnits.toString()) {
    markSaved();
    included.addListener(notifyListeners);
    price.addListener(notifyListeners);
  }

  final TextEditingController included;
  final TextEditingController price;
  DateTime _startsAt;
  bool _wholeAddress;
  List<BookingTable>? _tables;

  DateTime get startsAt => _startsAt;

  bool get wholeAddress => _wholeAddress;

  List<BookingTable> tablesOr(List<BookingTable> proposed) => _tables ?? proposed;

  @override
  List<Object?> get content => [_startsAt, _wholeAddress, _tables?.numbers, included.text.trim(), price.text];

  @override
  bool get isComplete => included.text.trim().isNotEmpty;

  void changeHour(DateTime startsAt) {
    _startsAt = startsAt;
    _tables = null;
    notifyListeners();
  }

  void keepWholeAddress({required bool whole}) {
    _wholeAddress = whole;
    notifyListeners();
  }

  void chooseTables(List<BookingTable> tables) {
    _tables = tables;
    notifyListeners();
  }

  PartyOffer offer(List<BookingTable> proposed) => PartyOffer(
    startsAt: _startsAt,
    included: included.text.trim(),
    pricePerPerson: int.tryParse(price.text),
    wholeAddress: _wholeAddress,
    tableIds: _wholeAddress ? const [] : [for (final table in tablesOr(proposed)) table.id],
  );

  @override
  void dispose() {
    included.dispose();
    price.dispose();
    super.dispose();
  }
}
