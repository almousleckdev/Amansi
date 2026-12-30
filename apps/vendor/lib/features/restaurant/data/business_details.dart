class BusinessDetails {
  const BusinessDetails({
    required this.displayName,
    required this.description,
    required this.phoneNumber,
    required this.email,
  });

  final String displayName;
  final String? description;
  final String phoneNumber;
  final String email;

  Map<String, dynamic> toJson() => {
    'displayName': displayName,
    'description': description,
    'businessPhoneNumber': phoneNumber,
    'businessEmail': email,
  };
}
