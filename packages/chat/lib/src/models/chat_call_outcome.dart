enum ChatCallOutcome {
  answered,
  rejected,
  missed,
  failed;

  static ChatCallOutcome parse(String? value) => switch (value) {
    'ANSWERED' => answered,
    'REJECTED' => rejected,
    'MISSED' => missed,
    _ => failed,
  };
}
