class HoursAndMinutes {
  const HoursAndMinutes({required this.hours, required this.minutes});

  factory HoursAndMinutes.of(Duration duration) =>
      HoursAndMinutes(hours: duration.inHours, minutes: duration.inMinutes.remainder(60));

  final int hours;
  final int minutes;

  String get paddedMinutes => minutes.toString().padLeft(2, '0');
}
