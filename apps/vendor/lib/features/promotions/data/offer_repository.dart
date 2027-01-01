import 'package:amansi_network/amansi_network.dart';
import 'feast.dart';
import 'offer.dart';
import 'offer_action.dart';
import 'offer_details.dart';
import 'offer_kind.dart';
import 'offer_status.dart';
import 'promotion_details.dart';
import 'promotion_preview.dart';

abstract interface class OfferRepository {
  Future<ApiPage<Offer>> list(OfferKind kind, {required int page, required int size, OfferStatus? status});

  Future<String> save(OfferDetails details, {String? id});

  Future<OfferStatus> act(OfferKind kind, String id, OfferAction action);

  Future<PromotionPreview> preview(PromotionDetails details);

  Future<void> remove(Offer offer);

  Future<List<Feast>> feasts();
}
