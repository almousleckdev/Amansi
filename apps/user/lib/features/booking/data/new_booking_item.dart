
class NewBookingItem {
  const NewBookingItem({required this.productId, required this.optionIds, required this.quantity});

  final String productId;
  final List<String> optionIds;
  final int quantity;

  Map<String, dynamic> toJson() => {'productId': productId, 'optionIds': optionIds, 'quantity': quantity};
}
