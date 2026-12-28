enum CallStatus {
  ringing,
  connecting,
  connected,
  ended;

  static CallStatus parse(String? value) => switch (value) {
    'RINGING' => ringing,
    'CONNECTING' => connecting,
    'CONNECTED' => connected,
    _ => ended,
  };
}
