class CallJoinKey {
  const CallJoinKey({required this.url, required this.token});

  factory CallJoinKey.fromJson(Map<String, dynamic> json) =>
      CallJoinKey(url: json['url'] as String, token: json['token'] as String);

  final String url;
  final String token;
}
