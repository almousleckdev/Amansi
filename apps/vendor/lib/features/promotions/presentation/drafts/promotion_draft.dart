import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../../../menu/data/restaurant_menu.dart';
import '../../data/feast.dart';
import '../../data/offer_period.dart';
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
      _feastId = details?.feastId,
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
  String? _feastId;
  OfferPeriod? _feastPeriod;
  OfferPeriod? _ownPeriod;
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
  String? get feastId => _feastId;
  PromotionSelection get selection => _selection;
  PromotedDishes get promoted => _promoted;
  PromotionHours get hours => PromotionHours(weekdays: _weekdays, from: _from, until: _until);

  @override
  List<DiscountKind> get availableKinds => [
    ...super.availableKinds,
    if (!_selection.isWholeMenu) DiscountKind.oneFree,
    if (_selection.canBeASetMenu) DiscountKind.setPrice,
  ];

  @override
  PromotionDetails get details => PromotionDetails(
    name: name.text.trim(),
    audience: _audience,
    terms: terms,
    period: period,
    locationIds: _everywhere ? const [] : _locationIds.toList(),
    budget: OfferDraft.amountOf(budget),
    occasion: _occasion ?? PromotionOccasion.other,
    feastId: _feastId,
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
    _feastId,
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

  void chooseFeast(Feast feast) {
    chooseOccasion(PromotionOccasion.feast, proposedName: feast.name);
    _feastId = feast.id;
    _proposePeriodOf(feast);
    notifyListeners();
  }

  void _proposePeriodOf(Feast feast) {
    final first = feast.firstDay;
    final last = feast.lastDay;
    if (first == null || last == null) return;
    final proposed = OfferPeriod(
      start: first.isAfter(start) ? first : start,
      end: DateTime(last.year, last.month, last.day, 23, 59),
    );
    _ownPeriod = period;
    _feastPeriod = proposed;
    changePeriod(proposed);
  }

  void _forgetFeast() {
    final own = _ownPeriod;
    if (own != null && (_feastPeriod?.matches(period) ?? false)) changePeriod(own);
    _feastId = null;
    _feastPeriod = null;
    _ownPeriod = null;
  }

  void chooseOccasion(PromotionOccasion occasion, {required String proposedName}) {
    _forgetFeast();
    _occasion = occasion;
    if (name.text.trim().isEmpty || name.text == _proposedName) name.text = proposedName;
    _proposedName = proposedName;
    if (occasion == PromotionOccasion.quietHours && hours.isWholeDay) limitHours(limited: true);
    notifyListeners();
  }

  void chooseWholeMenu() {
    _select(const PromotionSelection.wholeMenu());
  }

  void chooseDishes(PromotedDishes promoted, RestaurantMenu menu) {
    _promoted = promoted;
    maxDiscount.clear();
    _select(promoted.selectionIn(menu));
  }

  void _select(PromotionSelection selection) {
    _selection = selection;
    if (!availableKinds.contains(kind)) chooseKind(DiscountKind.percentage);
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
