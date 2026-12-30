import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:user_app/features/tips/data/order_tip_status_dto.dart';
import 'package:user_app/features/tips/data/started_tip_dto.dart';
import 'package:user_app/features/tips/data/tip_dto.dart';
import 'package:user_app/features/tips/data/tip_page_dto.dart';
import 'package:user_app/features/tips/data/tip_repository.dart';
import 'package:user_app/features/tips/data/tip_status.dart';

class FakeTipRepository implements TipRepository {
  OrderTipStatusDto status = tipStatus();
  List<TipDto> givenTips = [];
  List<TipStatus> confirmations = [TipStatus.captured];
  ApiException? startFailure;
  final List<String> calls = [];
  int confirmCalls = 0;

  @override
  Future<OrderTipStatusDto> statusOf(String orderId) async {
    calls.add('status:$orderId');
    return status;
  }

  @override
  Future<StartedTipDto> start(String orderId, int amountMinorUnits) async {
    calls.add('start:$orderId:$amountMinorUnits');
    if (startFailure != null) throw startFailure!;
    return StartedTipDto(
      tipId: 'tip-1',
      status: TipStatus.pending,
      amount: MoneyDto(amountMinorUnits: amountMinorUnits, currency: 'XOF'),
      clientSecret: 'secret_tip',
      publishableKey: 'pk_test',
    );
  }

  @override
  Future<TipDto> confirm(String orderId) async {
    calls.add('confirm:$orderId');
    final index = confirmCalls < confirmations.length ? confirmCalls : confirmations.length - 1;
    confirmCalls++;
    return tip(status: confirmations[index]);
  }

  @override
  Future<TipPageDto> history({required int page}) async {
    calls.add('history:$page');
    return TipPageDto(items: givenTips, page: page, size: 20, total: givenTips.length);
  }
}

OrderTipStatusDto tipStatus({bool canTip = true, String? reason, TipDto? given}) => OrderTipStatusDto(
  canTip: canTip,
  reason: reason,
  tip: given,
  minAmountMinorUnits: 500,
  maxAmountMinorUnits: 50000,
  currency: 'XOF',
);

TipDto tip({
  String id = 'tip-1',
  String orderReference = 'AMS-1234',
  String businessName = 'Chez Awa',
  int amount = 1000,
  TipStatus status = TipStatus.captured,
}) => TipDto(
  id: id,
  orderId: 'order-1',
  orderReference: orderReference,
  businessName: businessName,
  amount: MoneyDto(amountMinorUnits: amount, currency: 'XOF'),
  status: status,
  capturedAt: DateTime.utc(2026, 10, 8, 12),
  createdAt: DateTime.utc(2026, 10, 8, 12),
);
