class RequiredDocuments {
  const RequiredDocuments._();

  static const _base = ['PROFILE_PHOTO', 'NATIONAL_ID_FRONT', 'NATIONAL_ID_BACK', 'LICENSE_FRONT', 'LICENSE_BACK'];

  static List<String> typesFor(String? vehicleType) {
    final needsRegistration = vehicleType != null && vehicleType != 'BICYCLE';
    return [..._base, if (needsRegistration) 'VEHICLE_REGISTRATION'];
  }
}
