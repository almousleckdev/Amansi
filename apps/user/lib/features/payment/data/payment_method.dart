enum PaymentMethod {
  card(isAvailable: true),
  orangeMoney(isAvailable: false),
  moovMoney(isAvailable: false);

  const PaymentMethod({required this.isAvailable});

  final bool isAvailable;
}
