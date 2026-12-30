enum TeamRole {
  owner('OWNER'),
  manager('MANAGER'),
  staff('STAFF');

  const TeamRole(this.apiName);

  factory TeamRole.fromApi(String name) =>
      values.firstWhere((role) => role.apiName == name, orElse: () => throw FormatException('unknown team role', name));

  static const assignable = [staff, manager];

  final String apiName;
}
