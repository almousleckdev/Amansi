class BookingTable {
  const BookingTable({required this.id, required this.number, required this.seats, this.area});

  factory BookingTable.fromJson(Map<String, dynamic> json) => BookingTable(
    id: json['id'] as String,
    number: (json['number'] as num).toInt(),
    seats: (json['seats'] as num).toInt(),
    area: json['area'] as String?,
  );

  final String id;
  final int number;
  final int seats;
  final String? area;
}
