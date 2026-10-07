
class RatingSummaryDto {
  const RatingSummaryDto({required this.average, required this.count, this.distribution = const {}});

  factory RatingSummaryDto.fromJson(Map<String, dynamic> json) => RatingSummaryDto(
        average: (json['average'] as num).toDouble(),
        count: (json['count'] as num).toInt(),
        distribution: {
          for (final entry in ((json['distribution'] as Map?) ?? const {}).entries)
            int.parse(entry.key.toString()): (entry.value as num).toInt(),
        },
      );

  final double average;
  final int count;
  final Map<int, int> distribution;

  int countFor(int stars) => distribution[stars] ?? 0;

  double shareOf(int stars) => count == 0 ? 0 : countFor(stars) / count;
}
