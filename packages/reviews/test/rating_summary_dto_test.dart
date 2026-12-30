import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a rating summary with its distribution', () {
    final summary = RatingSummaryDto.fromJson({
      'average': 4.3,
      'count': 3,
      'distribution': {'5': 1, '4': 2, '3': 0, '2': 0, '1': 0},
    });

    expect(summary.average, 4.3);
    expect(summary.count, 3);
    expect(summary.countFor(5), 1);
    expect(summary.countFor(4), 2);
    expect(summary.countFor(1), 0);
  });

  test('a location rating without a distribution still parses', () {
    final summary = RatingSummaryDto.fromJson({'average': 4.8, 'count': 124});

    expect(summary.average, 4.8);
    expect(summary.count, 124);
    expect(summary.countFor(5), 0);
  });

  test('the share of a star is its count over the total, zero when empty', () {
    final summary = RatingSummaryDto.fromJson({
      'average': 4.5,
      'count': 4,
      'distribution': {'5': 2, '4': 2},
    });

    expect(summary.shareOf(5), 0.5);
    expect(summary.shareOf(1), 0);
    expect(RatingSummaryDto.fromJson({'average': 0, 'count': 0, 'distribution': {}}).shareOf(5), 0);
  });
}
