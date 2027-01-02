class TableGift {
  const TableGift({required this.id, required this.dishName, this.customerName});

  factory TableGift.fromJson(Map<String, dynamic> json) => TableGift(
    id: json['id'] as String,
    dishName: json['dishName'] as String,
    customerName: json['customerName'] as String?,
  );

  final String id;
  final String dishName;
  final String? customerName;
}
