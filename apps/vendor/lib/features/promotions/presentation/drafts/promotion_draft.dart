import 'package:flutter/widgets.dart';

import '../../data/discount_kind.dart';
import '../../data/promotion.dart';
import '../../data/promotion_audience.dart';
import '../../data/promotion_details.dart';
import 'discount_draft.dart';
import 'offer_draft.dart';

class PromotionDraft extends DiscountDraft {
  PromotionDraft({required super.now, Promotion? promotion})
    : _audience = promotion?.details.audience ?? PromotionAudience.everyone,
      _locationIds = {...?promotion?.details.locationIds},
      _everywhere = promotion?.details.locationIds.isEmpty ?? true,
      super(details: promotion?.details, usualKind: DiscountKind.percentage) {
    name = addField(promotion?.details.name);
    budget = addField(promotion?.details.budget);
    markSaved();
  }

  late final TextEditingController name;
  late final TextEditingController budget;
  PromotionAudience _audience;
  Set<String> _locationIds;
  bool _everywhere;

  PromotionAudience get audience => _audience;
  bool get everywhere => _everywhere;
  Set<String> get locationIds => _locationIds;

  @override
  PromotionDetails get details => PromotionDetails(
    name: name.text.trim(),
    audience: _audience,
    terms: terms,
    period: period,
    locationIds: _everywhere ? const [] : _locationIds.toList(),
    budget: OfferDraft.amountOf(budget),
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
  ];

  @override
  bool get isComplete =>
      super.isComplete &&
      name.text.trim().isNotEmpty &&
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
}
