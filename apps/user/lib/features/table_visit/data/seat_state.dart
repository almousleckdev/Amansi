enum SeatState {
  free('FREE'),
  yours('YOURS'),
  inUse('IN_USE');

  const SeatState(this.apiValue);

  final String apiValue;

  static SeatState parse(String value) => values.firstWhere((state) => state.apiValue == value);
}
