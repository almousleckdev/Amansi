import 'progress_target.dart';

class OrderProgressToken {
  const OrderProgressToken({required this.value, this.target});

  final String value;
  final ProgressTarget? target;
}
