enum DocumentState {
  valid,
  expiringSoon,
  expired,
  noExpirySet,
  missing;

  static DocumentState parse(String value) => switch (value) {
    'VALID' => DocumentState.valid,
    'EXPIRING_SOON' => DocumentState.expiringSoon,
    'EXPIRED' => DocumentState.expired,
    'NO_EXPIRY_SET' => DocumentState.noExpirySet,
    _ => DocumentState.missing,
  };
}
