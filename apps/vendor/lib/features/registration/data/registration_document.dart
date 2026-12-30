enum RegistrationDocument {
  certificate('certificate', required: true),
  ownerIdFront('ownerIdFront', required: true),
  ownerIdBack('ownerIdBack', required: true),
  logo('logo', required: false);

  const RegistrationDocument(this.field, {required this.required});

  final String field;
  final bool required;
}
