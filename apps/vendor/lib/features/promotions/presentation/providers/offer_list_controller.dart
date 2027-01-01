import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/api_page.dart';
import '../../../../core/state/paged_list_controller.dart';
import '../../data/offer.dart';
import '../../data/offer_action.dart';
import '../../data/offer_details.dart';
import '../../data/offer_kind.dart';
import '../../data/offer_status.dart';

class OfferListController extends PagedListController<Offer> {
  OfferListController(this._kind);

  final OfferKind _kind;

  @override
  Future<ApiPage<Offer>> loadPage(int page) =>
      ref.read(offerRepositoryProvider).list(_kind, page: page, size: PagedListController.pageSize);

  @override
  Object idOf(Offer item) => item.record.id;

  Future<String> save(OfferDetails details, {String? id}) async {
    late String savedId;
    await changeAndReload(() async => savedId = await ref.read(offerRepositoryProvider).save(details, id: id));
    return savedId;
  }

  Future<void> remove(Offer offer) => changeAndReload(() => ref.read(offerRepositoryProvider).remove(offer));

  Future<OfferStatus> act(String id, OfferAction action) async {
    late OfferStatus status;
    await changeAndReload(() async => status = await ref.read(offerRepositoryProvider).act(_kind, id, action));
    return status;
  }
}
