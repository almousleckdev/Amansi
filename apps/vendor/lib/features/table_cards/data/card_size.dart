enum CardSize {
  large(1),
  medium(2),
  small(3);

  const CardSize(this.cardsAcross);

  final int cardsAcross;

  int get perPage => cardsAcross * cardsAcross;

  int pagesFor(int cards) => (cards / perPage).ceil();
}
