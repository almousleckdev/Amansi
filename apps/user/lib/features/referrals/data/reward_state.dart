enum RewardState {
  available('AVAILABLE'),
  used('USED'),
  expired('EXPIRED');

  const RewardState(this.apiValue);

  final String apiValue;

  static RewardState parse(String? value) =>
      values.firstWhere((state) => state.apiValue == value, orElse: () => expired);
}
