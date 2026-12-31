class AmansiDayStripEntry {
  const AmansiDayStripEntry({
    required this.weekday,
    required this.day,
    required this.semanticLabel,
    this.marked = false,
  });

  final String weekday;
  final String day;
  final String semanticLabel;
  final bool marked;
}
