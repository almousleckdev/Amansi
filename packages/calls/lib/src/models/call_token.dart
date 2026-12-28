class CallToken {
  const CallToken({required this.platform, required this.value, this.environment});

  final String platform;
  final String value;
  final String? environment;
}
