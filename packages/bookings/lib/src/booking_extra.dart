import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class BookingExtra {
  const BookingExtra({required this.id, required this.name, required this.price});

  factory BookingExtra.fromJson(Map<String, dynamic> json) => BookingExtra(
    id: json['id'] as String,
    name: json['name'] as String,
    price: MoneyDto.fromJson(json['price'] as Map<String, dynamic>),
  );

  static List<BookingExtra> listFromJson(Object? json) => [
    for (final extra in json as List<dynamic>? ?? const []) BookingExtra.fromJson(extra as Map<String, dynamic>),
  ];

  final String id;
  final String name;
  final MoneyDto price;
}
