class CustomerProfileDto {
  const CustomerProfileDto({
    required this.id,
    this.phoneNumber,
    this.name,
    this.email,
    this.avatarUrl,
    this.hasPassword = false,
  });

  final String id;
  final String? phoneNumber;
  final String? name;
  final String? email;
  final String? avatarUrl;
  final bool hasPassword;

  factory CustomerProfileDto.fromJson(Map<String, dynamic> json) => CustomerProfileDto(
    id: json['id'] as String,
    phoneNumber: json['phoneNumber'] as String?,
    name: json['name'] as String?,
    email: json['email'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    hasPassword: json['hasPassword'] as bool? ?? false,
  );
}
