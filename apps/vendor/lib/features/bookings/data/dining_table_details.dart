class DiningTableDetails {
  const DiningTableDetails({required this.number, required this.seats, this.area});

  final int number;
  final int seats;
  final String? area;

  Map<String, dynamic> toJson() => {'number': number, 'seats': seats, 'area': area};
}
