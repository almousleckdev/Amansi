class TableRange {
  const TableRange({required this.first, required this.last, required this.seats, this.area});

  static const most = 200;

  final int first;
  final int last;
  final int seats;
  final String? area;

  Map<String, dynamic> toJson() => {'first': first, 'last': last, 'seats': seats, 'area': area};
}
