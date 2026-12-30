import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/reviews/data/review_filter.dart';
import 'package:user_app/features/reviews/data/location_reviews_dto.dart';

void main() {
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
