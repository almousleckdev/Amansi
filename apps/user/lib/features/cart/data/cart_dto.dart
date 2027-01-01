import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'cart_location_dto.dart';
import 'cart_line_dto.dart';

class CartDto {
  const CartDto({
    this.location,
    required this.lines,
    required this.subtotal,
    this.savings,
    required this.canOrder,
    this.cannotOrderReason,
  });

  factory CartDto.fromJson(Map<String, dynamic> json) => CartDto(
    location: json['location'] == null ? null : CartLocationDto.fromJson(json['location'] as Map<String, dynamic>),
    lines: (json['lines'] as List).map((line) => CartLineDto.fromJson(line as Map<String, dynamic>)).toList(),
    subtotal: MoneyDto.fromJson(json['subtotal'] as Map<String, dynamic>),
    savings: MoneyDto.tryFromJson(json['savings']),
    canOrder: json['canOrder'] as bool,
    cannotOrderReason: json['cannotOrderReason'] as String?,
  );

  factory CartDto.empty() => CartDto(lines: const [], subtotal: MoneyDto.zero('XOF'), canOrder: false);

  final CartLocationDto? location;
  final List<CartLineDto> lines;
  final MoneyDto subtotal;
  final MoneyDto? savings;
  final bool canOrder;
  final String? cannotOrderReason;

  bool get hasSavings => (savings?.amountMinorUnits ?? 0) > 0;

  MoneyDto get afterSavings => switch (savings) {
    final savings? => subtotal - savings,
    null => subtotal,
  };

  bool get isEmpty => lines.isEmpty;

  int get lineCount => lines.length;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);
}
