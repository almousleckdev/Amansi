import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/reviews/data/review_filter.dart';
import 'package:user_app/features/reviews/data/rating_summary_dto.dart';
import 'package:user_app/features/reviews/data/location_reviews_dto.dart';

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

  test('parses a page of reviews with optional comments', () {
    final reviews = LocationReviewsDto.fromJson({
      'summary': {
        'average': 3.5,
        'count': 2,
        'distribution': {'5': 1, '2': 1},
      },
      'reviews': {
        'items': [
          {
            'id': 'r-1',
            'reviewerName': 'Awa T.',
            'rating': 5,
            'comment': 'Délicieux',
            'createdAt': '2026-10-02T10:00:00Z',
          },
          {'id': 'r-2', 'reviewerName': 'Moussa K.', 'rating': 2, 'comment': null, 'createdAt': '2026-09-20T10:00:00Z'},
        ],
        'page': 0,
        'size': 20,
        'total': 2,
      },
    });

    expect(reviews.summary.count, 2);
    expect(reviews.items, hasLength(2));
    expect(reviews.items.first.reviewerName, 'Awa T.');
    expect(reviews.items.first.comment, 'Délicieux');
    expect(reviews.items.first.createdAt, DateTime.parse('2026-10-02T10:00:00Z'));
    expect(reviews.items.last.comment, isNull);
    expect(reviews.total, 2);
  });

  test('every filter has the value the backend expects', () {
    expect(ReviewFilter.all.apiValue, 'ALL');
    expect(ReviewFilter.recent.apiValue, 'RECENT');
    expect(ReviewFilter.positive.apiValue, 'POSITIVE');
    expect(ReviewFilter.negative.apiValue, 'NEGATIVE');
  });
}
