enum OwnerIdType {
  nationalId('NATIONAL_ID'),
  passport('PASSPORT');

  const OwnerIdType(this.code);

  final String code;
}
