enum CallEndReason {
  rejected,
  missed,
  cancelled,
  failed,
  hungUp,
  timeLimit,
  orderEnded,
  connectionLost;

  static CallEndReason parse(String? value) => switch (value) {
    'REJECTED' => rejected,
    'MISSED' => missed,
    'CANCELLED' => cancelled,
    'HUNG_UP' => hungUp,
    'TIME_LIMIT' => timeLimit,
    'ORDER_ENDED' => orderEnded,
    'CONNECTION_LOST' => connectionLost,
    _ => failed,
  };
}
