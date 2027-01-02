class SlotDto {
  const SlotDto({required this.startsAt, required this.available, required this.remainingSeats});

  factory SlotDto.fromJson(Map<String, dynamic> json) => SlotDto(
    startsAt: DateTime.parse(json['startsAt'] as String),
    available: json['available'] as bool,
    remainingSeats: (json['remainingSeats'] as num).toInt(),
  );

  final DateTime startsAt;
  final bool available;
  final int remainingSeats;

  SlotDto get regardlessOfSeats => SlotDto(startsAt: startsAt, available: true, remainingSeats: remainingSeats);
}
