class OrderRecipient {
  const OrderRecipient({required this.address, this.name, this.phone, this.label});

  factory OrderRecipient.fromJson(Map<String, dynamic> json) {
    String? text(String field) {
      final value = (json[field] as String?)?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    return OrderRecipient(
      name: text('recipientName'),
      phone: text('recipientPhone'),
      label: text('label'),
      address: [
        ?text('street'),
        ?text('landmark'),
        ?text('neighborhood'),
        ?text('city'),
        ?text('buildingDetails'),
      ].join(', '),
    );
  }

  final String? name;
  final String? phone;
  final String? label;
  final String address;
}
