import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/api_page.dart';
import '../../../../core/state/paged_list_controller.dart';
import '../../data/review_filter.dart';
import '../../data/vendor_review.dart';

class ReviewListController extends PagedListController<VendorReview> {
  ReviewListController(this._filter);

  final ReviewFilter _filter;

  @override
  Future<ApiPage<VendorReview>> loadPage(int page) =>
      ref.read(reviewRepositoryProvider).list(_filter, page: page, size: PagedListController.pageSize);

  @override
  Object idOf(VendorReview item) => item.review.id;

  Future<void> answer(VendorReview changed, Future<VendorReview> Function() send) async {
    late VendorReview answered;
    await change(
      () async => answered = await send(),
      (current) => current.mapped((entry) => idOf(entry) == idOf(changed) ? answered : entry),
    );
  }
}
