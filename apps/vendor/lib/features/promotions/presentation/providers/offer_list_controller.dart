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

  Future<void> save(OfferDetails details, {String? id}) =>
      changeAndReload(() => ref.read(offerRepositoryProvider).save(details, id: id));

  Future<void> remove(Offer offer) => changeAndReload(() => ref.read(offerRepositoryProvider).remove(offer));

  Future<OfferStatus> act(Offer offer, OfferAction action) async {
    late OfferStatus status;
    await changeAndReload(() async => status = await ref.read(offerRepositoryProvider).act(offer, action));
    return status;
  }
}
