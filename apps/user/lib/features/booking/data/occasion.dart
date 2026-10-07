
enum Occasion {
  dinner('DINNER'),
  lunch('LUNCH'),
  birthday('BIRTHDAY'),
  anniversary('ANNIVERSARY'),
  business('BUSINESS'),
  other('OTHER');

  const Occasion(this.apiValue);

  final String apiValue;

  static Occasion parse(String value) => values.firstWhere((occasion) => occasion.apiValue == value);
}
