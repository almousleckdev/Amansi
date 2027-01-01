class PushTap {
  const PushTap({
    required this.type,
    this.notificationId,
    this.conversationId,
    this.orderId,
    this.bookingId,
    this.visitId,
    this.title,
    this.body,
    this.ringFor = Duration.zero,
    this.data = const {},
  });

  factory PushTap.fromData(Map<String, dynamic> data, {String? title, String? body}) => PushTap(
    type: data['type'] as String? ?? '',
    notificationId: data['notificationId'] as String?,
    conversationId: data['conversationId'] as String?,
    orderId: data['orderId'] as String?,
    bookingId: data['bookingId'] as String?,
    visitId: data['visitId'] as String?,
    title: title ?? data['title'] as String?,
    body: body ?? data['body'] as String?,
    ringFor: Duration(seconds: int.tryParse(data['ringSeconds'] as String? ?? '') ?? 0),
    data: data,
  );

  static const _callTypes = {'INCOMING_CALL', 'CALL_ENDED'};

  static bool isCall(Map<String, dynamic> data) => _callTypes.contains(data['type']);

  final String type;
  final String? notificationId;
  final String? conversationId;
  final String? orderId;
  final String? bookingId;
  final String? visitId;
  final String? title;
  final String? body;
  final Duration ringFor;
  final Map<String, dynamic> data;

  bool get rings => ringFor > Duration.zero;
}
