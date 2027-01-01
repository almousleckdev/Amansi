import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/promotions/data/feast.dart';
import 'package:vendor_app/features/promotions/data/offer.dart';
import 'package:vendor_app/features/promotions/data/offer_action.dart';
import 'package:vendor_app/features/promotions/data/offer_details.dart';
import 'package:vendor_app/features/promotions/data/offer_kind.dart';
import 'package:vendor_app/features/promotions/data/offer_repository.dart';
import 'package:vendor_app/features/promotions/data/offer_status.dart';
import 'package:vendor_app/features/promotions/data/promotion_details.dart';
import 'package:vendor_app/features/promotions/data/promotion_preview.dart';

class FakeOfferRepository implements OfferRepository {
  List<Offer> offers = [];
  List<Feast> calendar = [];
  ApiException? listFailure;
  ApiException? actionFailure;
  ApiException? publishFailure;
  PromotionPreview previewAnswer = const PromotionPreview();
  final List<PromotionDetails> previewed = [];
  OfferStatus answer = OfferStatus.active;
  final List<String> actions = [];
  final List<(String?, OfferDetails)> saved = [];
  int lists = 0;

  @override
  Future<ApiPage<Offer>> list(OfferKind kind, {required int page, required int size, OfferStatus? status}) async {
    lists++;
    if (listFailure case final failure?) throw failure;
    final found = offers
        .where((offer) => offer.kind == kind && (status == null || offer.record.status == status))
        .toList();
    return ApiPage(items: found.skip(page * size).take(size).toList(), page: page, size: size, total: found.length);
  }

  @override
  Future<String> save(OfferDetails details, {String? id}) async {
    if (actionFailure case final failure?) throw failure;
    saved.add((id, details));
    return id ?? 'new';
  }

  @override
  Future<OfferStatus> act(OfferKind kind, String id, OfferAction action) async {
    if ((actionFailure ?? publishFailure) case final failure?) throw failure;
    actions.add('${action.apiName} $id');
    return answer;
  }

  @override
  Future<PromotionPreview> preview(PromotionDetails details) async {
    previewed.add(details);
    return previewAnswer;
  }

  @override
  Future<void> remove(Offer offer) async {
    if (actionFailure case final failure?) throw failure;
    actions.add('remove ${offer.record.id}');
    offers = offers.where((known) => known.record.id != offer.record.id).toList();
  }

  @override
  Future<List<Feast>> feasts() async => calendar;
}
