import 'package:amansi_network/amansi_network.dart';

import 'campaign.dart';
import 'coupon.dart';
import 'feast.dart';
import 'offer.dart';
import 'offer_action.dart';
import 'offer_details.dart';
import 'offer_kind.dart';
import 'offer_repository.dart';
import 'offer_status.dart';
import 'promotion.dart';
import 'promotion_details.dart';
import 'promotion_preview.dart';

class ApiOfferRepository implements OfferRepository {
  const ApiOfferRepository(this._client);

  final ApiClient _client;

  static String _root(OfferKind kind) => '${ApiActor.vendor.apiRoot}/${kind.apiPath}';

  static Offer _read(OfferKind kind, Map<String, dynamic> json) => switch (kind) {
    OfferKind.promotion => Promotion.fromJson(json),
    OfferKind.coupon => Coupon.fromJson(json),
    OfferKind.campaign => Campaign.fromJson(json),
  };

  @override
  Future<ApiPage<Offer>> list(OfferKind kind, {required int page, required int size, OfferStatus? status}) async {
    final response = await _client.get(
      _root(kind),
      queryParameters: {'status': ?status?.apiName, 'page': page, 'size': size},
    );
    return ApiPage.fromJson(response.data as Map<String, dynamic>, (item) => _read(kind, item));
  }

  @override
  Future<String> save(OfferDetails details, {String? id}) async {
    final root = _root(details.kind);
    final response = id == null
        ? await _client.post(root, data: details.toJson())
        : await _client.put('$root/$id', data: details.toJson());
    return (response.data as Map<String, dynamic>)['id'] as String;
  }

  @override
  Future<OfferStatus> act(OfferKind kind, String id, OfferAction action) async {
    final response = await _client.post('${_root(kind)}/$id/${action.apiName}');
    return OfferStatus.fromApi((response.data as Map<String, dynamic>)['status'] as String);
  }

  @override
  Future<PromotionPreview> preview(PromotionDetails details) async {
    final response = await _client.post('${_root(details.kind)}/preview', data: details.toJson());
    return PromotionPreview.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> remove(Offer offer) => _client.delete('${_root(offer.kind)}/${offer.record.id}');

  @override
  Future<List<Feast>> feasts() async {
    final response = await _client.get('${ApiActor.vendor.apiRoot}/feasts');
    return [for (final item in response.data as List<dynamic>) Feast.fromJson(item as Map<String, dynamic>)];
  }
}
