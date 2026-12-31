class FirstTables {
  const FirstTables({this.ofTwo = 0, this.ofFour = 0, this.ofEight = 0});

  static const most = 200;

  final int ofTwo;
  final int ofFour;
  final int ofEight;

  int get count => ofTwo + ofFour + ofEight;

  int get seats => ofTwo * 2 + ofFour * 4 + ofEight * 8;

  FirstTables copyWith({int? ofTwo, int? ofFour, int? ofEight}) =>
      FirstTables(ofTwo: ofTwo ?? this.ofTwo, ofFour: ofFour ?? this.ofFour, ofEight: ofEight ?? this.ofEight);

  Map<String, dynamic> toJson() => {'tablesOfTwo': ofTwo, 'tablesOfFour': ofFour, 'tablesOfEight': ofEight};
}
