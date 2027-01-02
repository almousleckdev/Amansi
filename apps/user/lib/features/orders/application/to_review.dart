import '../data/order_dto.dart';
import '../data/visit_to_review.dart';

class ToReview {
  const ToReview({required this.visits, required this.orders});

  final List<VisitToReview> visits;
  final List<OrderDto> orders;

  bool get isEmpty => visits.isEmpty && orders.isEmpty;
}
