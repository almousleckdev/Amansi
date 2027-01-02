import 'package:flutter/widgets.dart';
import 'package:amansi_bookings/amansi_bookings.dart';

import '../../../core/forms/form_draft.dart';
import 'extra_offer_draft.dart';

class ExtraOffersDraft extends FormDraft {
  ExtraOffersDraft(List<ExtraOffer> saved) : _extras = [for (final offer in saved) ExtraOfferDraft(offer)] {
    markSaved();
    _extras.forEach(_follow);
  }

  final List<ExtraOfferDraft> _extras;

  List<ExtraOfferDraft> get extras => List.unmodifiable(_extras);

  bool get canAdd => _extras.length < ExtraOffer.most;

  List<ExtraOffer> get offers => [for (final extra in _extras) extra.offer];

  @override
  List<Object?> get content => [for (final offer in offers) offer.toJson()];

  @override
  bool get isComplete => offers.every((offer) => offer.name.isNotEmpty);

  void _follow(ExtraOfferDraft extra) {
    extra.name.addListener(notifyListeners);
    extra.price.addListener(notifyListeners);
  }

  void add() {
    final extra = ExtraOfferDraft();
    _extras.add(extra);
    _follow(extra);
    notifyListeners();
  }

  void remove(ExtraOfferDraft extra) {
    _extras.remove(extra);
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) => extra.dispose());
  }

  void changeDaysAhead(ExtraOfferDraft extra, int days) {
    extra.daysAhead = days;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final extra in _extras) {
      extra.dispose();
    }
    super.dispose();
  }
}
