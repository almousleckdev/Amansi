enum ChatRole {
  customer,
  vendor,
  rider,
  support;

  static ChatRole parse(String? value) {
    for (final role in values) {
      if (role.apiValue == value) return role;
    }
    return ChatRole.support;
  }

  String get apiValue => name.toUpperCase();
}
