import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:user_app/core/order_progress/order_progress_api.dart';

class FakeOrderProgressApi implements OrderProgressApi {
  final List<(String, String?, String)> registered = [];
  final List<String> asked = [];
  ApiErrorKind? failure;
  String stage = 'COOKING';
  List<String> bookings = [];

  @override
  Future<OrderProgressCard> card(ProgressTarget target, {required String language}) async {
    asked.add(target.id);
    _failIfAsked();
    return OrderProgressCard(target: target, stage: stage, percent: 20, headline: language, updatedAt: 1);
  }

  @override
  Future<List<String>> currentBookings() async => bookings;

  @override
  Future<void> register(OrderProgressToken token, {required String environment}) async {
    registered.add((token.value, token.target?.id, environment));
    _failIfAsked();
  }

  void _failIfAsked() {
    final kind = failure;
    if (kind != null) throw ApiException(kind: kind);
  }
}
