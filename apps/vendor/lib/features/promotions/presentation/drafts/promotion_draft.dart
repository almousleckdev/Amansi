import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../../../menu/data/restaurant_menu.dart';
import '../../data/discount_kind.dart';
import '../../data/promotion_audience.dart';
import '../../data/promotion_details.dart';
import '../../data/promotion_hours.dart';
import '../../data/promotion_occasion.dart';
import '../../data/promotion_selection.dart';
import 'discount_draft.dart';
import 'offer_draft.dart';
import 'promoted_dishes.dart';

class PromotionDraft extends DiscountDraft {
  PromotionDraft({required super.now, PromotionDetails? details})
    : _audience = details?.audience ?? PromotionAudience.everyone,
      _locationIds = {...?details?.locationIds},
      _everywhere = details?.locationIds.isEmpty ?? true,
      _occasion = details?.occasion,
      _selection = details?.selection ?? const PromotionSelection.wholeMenu(),
      _promoted = PromotedDishes.of(details?.selection ?? const PromotionSelection.wholeMenu()),
      _weekdays = details?.hours?.weekdays ?? PromotionHours.everyDay,
      _from = details?.hours?.from,
      _until = details?.hours?.until,
      super(details: details, usualKind: DiscountKind.percentage) {
    name = addField(details?.name);
    budget = addField(details?.budget);
    markSaved();
  }

  static const _usualFrom = 15 * 60;
  static const _usualUntil = 17 * 60;

  late final TextEditingController name;
  late final TextEditingController budget;
  PromotionAudience _audience;
  Set<String> _locationIds;
  bool _everywhere;
  PromotionOccasion? _occasion;
  PromotionSelection _selection;
  PromotedDishes _promoted;
  Set<int> _weekdays;
  int? _from;
  int? _until;
  String _proposedName = '';

  PromotionAudience get audience => _audience;
  bool get everywhere => _everywhere;
  Set<String> get locationIds => _locationIds;
  PromotionOccasion? get occasion => _occasion;
  PromotionSelection get selection => _selection;
  PromotedDishes get promoted => _promoted;
  PromotionHours get hours => PromotionHours(weekdays: _weekdays, from: _from, until: _until);

  @override
  PromotionDetails get details => PromotionDetails(
    name: name.text.trim(),
    audience: _audience,
    terms: terms,
    period: period,
    locationIds: _everywhere ? const [] : _locationIds.toList(),
    budget: OfferDraft.amountOf(budget),
    occasion: _occasion ?? PromotionOccasion.other,
    selection: _selection,
    hours: hours.isEveryDay && hours.isWholeDay ? null : hours,
    description: OfferDraft.textOf(description),
    campaignId: campaignId,
    customerLimit: OfferDraft.amountOf(customerLimit),
    totalLimit: OfferDraft.amountOf(totalLimit),
  );

  @override
  List<Object?> get content => [
    ...super.content,
    _audience,
    _everywhere,
    ...[..._locationIds]..sort(),
    _occasion,
    jsonEncode(_selection.toJson()),
    jsonEncode(hours.toJson()),
  ];

  @override
  bool get isComplete =>
      super.isComplete &&
      name.text.trim().isNotEmpty &&
      _occasion != null &&
      !_selection.isEmpty &&
      hours.isValid &&
      !OfferDraft.isZero(budget) &&
      (_everywhere || _locationIds.isNotEmpty);

  void chooseAudience(PromotionAudience audience) {
    _audience = audience;
    notifyListeners();
  }

  void chooseEverywhere({required bool everywhere}) {
    _everywhere = everywhere;
    notifyListeners();
  }

  void toggleLocation(String id) {
    _locationIds = _locationIds.contains(id) ? _locationIds.difference({id}) : {..._locationIds, id};
    notifyListeners();
  }

  void chooseOccasion(PromotionOccasion occasion, {required String proposedName}) {
    _occasion = occasion;
    if (name.text.trim().isEmpty || name.text == _proposedName) name.text = proposedName;
    _proposedName = proposedName;
    if (occasion == PromotionOccasion.quietHours && hours.isWholeDay) limitHours(limited: true);
    notifyListeners();
  }

  void chooseWholeMenu() {
    _selection = const PromotionSelection.wholeMenu();
    notifyListeners();
  }

  void chooseDishes(PromotedDishes promoted, RestaurantMenu menu) {
    _promoted = promoted;
    _selection = promoted.selectionIn(menu);
    maxDiscount.clear();
    notifyListeners();
  }

  void toggleWeekday(int weekday) {
    _weekdays = _weekdays.contains(weekday) ? _weekdays.difference({weekday}) : {..._weekdays, weekday};
    notifyListeners();
  }

  void limitHours({required bool limited}) {
    _from = limited ? _usualFrom : null;
    _until = limited ? _usualUntil : null;
    notifyListeners();
  }

  void changeHours({int? from, int? until}) {
    _from = from ?? _from;
    _until = until ?? _until;
    notifyListeners();
  }
}
