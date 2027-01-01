import 'package:amansi_network/amansi_network.dart';

import '../../../core/state/api_page.dart';
import 'campaign.dart';
import 'coupon.dart';
import 'offer.dart';
import 'offer_action.dart';
import 'offer_details.dart';
import 'offer_kind.dart';
import 'offer_repository.dart';
import 'offer_status.dart';
import 'promotion.dart';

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
  Future<void> save(OfferDetails details, {String? id}) {
    final root = _root(details.kind);
    return id == null ? _client.post(root, data: details.toJson()) : _client.put('$root/$id', data: details.toJson());
  }

  @override
  Future<OfferStatus> act(Offer offer, OfferAction action) async {
    final response = await _client.post('${_root(offer.kind)}/${offer.record.id}/${action.apiName}');
    return OfferStatus.fromApi((response.data as Map<String, dynamic>)['status'] as String);
  }

  @override
  Future<void> remove(Offer offer) => _client.delete('${_root(offer.kind)}/${offer.record.id}');
}
