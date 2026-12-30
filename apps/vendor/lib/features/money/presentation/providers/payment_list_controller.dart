import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/api_page.dart';
import '../../../../core/state/paged_list_controller.dart';
import '../../data/order_payment.dart';
import '../../data/payment_filter.dart';
import '../../data/period_choice.dart';

class PaymentListController extends PagedListController<OrderPayment> {
  PaymentListController(this._choice, this._filter);

  final PeriodChoice _choice;
  final PaymentFilter _filter;

  @override
  Future<ApiPage<OrderPayment>> loadPage(int page) => ref
      .read(moneyRepositoryProvider)
      .orderPayments(
        _filter,
        _choice.endingAt(ref.read(clockProvider)()),
        page: page,
        size: PagedListController.pageSize,
      );

  @override
  Object idOf(OrderPayment item) => item.id;
}
