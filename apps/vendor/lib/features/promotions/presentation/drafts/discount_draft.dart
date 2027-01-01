import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../data/discount_details.dart';
import '../../data/discount_terms.dart';
import 'offer_draft.dart';

abstract class DiscountDraft extends OfferDraft {
  DiscountDraft({
    required super.now,
    required DiscountDetails? details,
    required DiscountKind usualKind,
    int? usualCustomerLimit,
  }) : _kind = details?.terms.kind ?? usualKind,
       _campaignId = details?.campaignId,
       super(usualLength: _usualLength, saved: details?.period) {
    final terms = details?.terms;
    description = addField(details?.description);
    value = addField(terms == null ? null : _written(terms));
    maxDiscount = addField(terms?.maxDiscount);
    minimumOrder = addField(terms?.minimumOrder);
    customerLimit = addField(details == null ? usualCustomerLimit : details.customerLimit);
    totalLimit = addField(details?.totalLimit);
  }

  static const _usualLength = Duration(days: 30);
  static const _highestPercentage = 7000;

  late final TextEditingController description;
  late final TextEditingController value;
  late final TextEditingController maxDiscount;
  late final TextEditingController minimumOrder;
  late final TextEditingController customerLimit;
  late final TextEditingController totalLimit;
  DiscountKind _kind;
  String? _campaignId;

  static String _written(DiscountTerms terms) {
    if (terms.kind != DiscountKind.percentage) return '${terms.value}';
    return terms.value % 100 == 0 ? '${terms.value ~/ 100}' : '${terms.value / 100}';
  }

  List<DiscountKind> get availableKinds => const [DiscountKind.percentage, DiscountKind.fixed];

  DiscountKind get kind => _kind;
  String? get campaignId => _campaignId;
  bool get isPercentage => _kind == DiscountKind.percentage;
  bool get asksValue => _kind != DiscountKind.oneFree;

  int? get _amount {
    if (!asksValue) return 1;
    if (!isPercentage) return OfferDraft.amountOf(value);
    final percent = double.tryParse(value.text.replaceAll(',', '.'));
    return percent == null ? null : (percent * 100).round();
  }

  bool get isPercentageTooHigh => isPercentage && (_amount ?? 0) > _highestPercentage;

  bool get isValueZero => _amount == 0;

  DiscountTerms get terms => DiscountTerms(
    kind: _kind,
    value: _amount!,
    maxDiscount: OfferDraft.amountOf(maxDiscount),
    minimumOrder: OfferDraft.amountOf(minimumOrder),
  );

  @override
  List<Object?> get content => [...super.content, _kind, _campaignId];

  @override
  bool get isComplete =>
      super.isComplete &&
      (_amount ?? 0) > 0 &&
      !isPercentageTooHigh &&
      ![maxDiscount, minimumOrder, customerLimit, totalLimit].any(OfferDraft.isZero);

  void chooseKind(DiscountKind kind) {
    if (kind == _kind) return;
    _kind = kind;
    value.clear();
    maxDiscount.clear();
    notifyListeners();
  }

  void chooseCampaign(String? id) {
    _campaignId = id;
    notifyListeners();
  }
}
