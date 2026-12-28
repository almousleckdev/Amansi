class CallAvailability {
  const CallAvailability({required this.available, required this.topic});

  factory CallAvailability.fromJson(Map<String, dynamic> json) =>
      CallAvailability(available: json['available'] as bool? ?? false, topic: json['topic'] as String);

  final bool available;
  final String topic;
}
