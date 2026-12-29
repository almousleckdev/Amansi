import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/order_progress/order_progress_api.dart';

class FakeOrderProgressApi implements OrderProgressApi {
  final List<(String, String?, String)> registered = [];
  final List<String> asked = [];
  ApiErrorKind? failure;
  String stage = 'COOKING';

  @override
  Future<OrderProgressCard> card(String orderId, {required String language}) async {
    asked.add(orderId);
    _failIfAsked();
    return OrderProgressCard(orderId: orderId, stage: stage, percent: 20, headline: language, updatedAt: 1);
  }

  @override
  Future<void> register(OrderProgressToken token, {required String environment}) async {
    registered.add((token.value, token.orderId, environment));
    _failIfAsked();
  }

  void _failIfAsked() {
    final kind = failure;
    if (kind != null) throw ApiException(kind: kind);
  }
}
