class OrderProgressCard {
  const OrderProgressCard({
    required this.orderId,
    required this.stage,
    required this.percent,
    required this.headline,
    required this.updatedAt,
    this.detail,
  });

  factory OrderProgressCard.fromJson(Map<String, dynamic> json) => OrderProgressCard(
    orderId: json['orderId'] as String,
    stage: json['stage'] as String,
    percent: json['percent'] as int,
    headline: json['headline'] as String,
    detail: json['detail'] as String?,
    updatedAt: json['updatedAt'] as int,
  );

  static const pushType = 'ORDER_PROGRESS';

  static OrderProgressCard? ofPush(Map<String, dynamic> data) {
    if (data['type'] != pushType) return null;
    final orderId = data['orderId'];
    final stage = data['stage'];
    final headline = data['headline'];
    final percent = int.tryParse('${data['percent']}');
    final updatedAt = int.tryParse('${data['updatedAt']}');
    if (orderId is! String || stage is! String || headline is! String || percent == null || updatedAt == null) {
      return null;
    }
    return OrderProgressCard(
      orderId: orderId,
      stage: stage,
      percent: percent,
      headline: headline,
      detail: data['detail'] as String?,
      updatedAt: updatedAt,
    );
  }

  final String orderId;
  final String stage;
  final int percent;
  final String headline;
  final String? detail;
  final int updatedAt;

  Map<String, Object?> toMap() => {
    'orderId': orderId,
    'stage': stage,
    'percent': percent,
    'headline': headline,
    'detail': detail,
    'updatedAt': updatedAt,
  };
}
