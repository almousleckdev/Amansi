enum RecipientGender {
  male('MALE'),
  female('FEMALE');

  const RecipientGender(this.apiValue);

  final String apiValue;

  static RecipientGender? parse(String? value) {
    if (value == null) return null;
    return values.firstWhere((gender) => gender.apiValue == value);
  }
}
