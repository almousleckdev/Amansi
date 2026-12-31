import 'offer_kind.dart';
import 'offer_period.dart';

abstract class OfferDetails {
  const OfferDetails({required this.period});

  final OfferPeriod period;

  OfferKind get kind;

  Map<String, dynamic> toJson();
}
