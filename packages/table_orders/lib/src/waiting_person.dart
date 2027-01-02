class WaitingPerson {
  const WaitingPerson({required this.requestId, this.name, this.avatarUrl});

  factory WaitingPerson.fromJson(Map<String, dynamic> json) => WaitingPerson(
    requestId: json['requestId'] as String,
    name: json['name'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
  );

  static List<WaitingPerson> listFromJson(Object? json) => [
    for (final person in json as List<dynamic>? ?? const []) WaitingPerson.fromJson(person as Map<String, dynamic>),
  ];

  final String requestId;
  final String? name;
  final String? avatarUrl;
}
