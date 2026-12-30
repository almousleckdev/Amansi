import 'package:amansi_network/testing.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/reviews/data/api_review_repository.dart';
import 'package:vendor_app/features/reviews/data/review_filter.dart';

void main() {
  late RecordingHttpAdapter server;
  late ApiReviewRepository reviews;

  setUp(() {
    server = RecordingHttpAdapter();
    reviews = ApiReviewRepository(server.client);
    server.nextResponse = {
      'summary': {
        'average': 4.6,
        'count': 12,
        'distribution': {'5': 8, '4': 4},
      },
      'reviews': {
        'items': [
          {
            'id': 'r1',
            'reviewerName': 'Moussa K.',
            'reviewerAvatarUrl': null,
            'locationName': 'Badala',
            'rating': 4,
            'comment': null,
            'createdAt': '2026-12-27T12:00:00Z',
            'hidden': true,
            'reply': null,
            'reportedByYou': true,
          },
        ],
        'page': 0,
        'size': 20,
        'total': 1,
      },
    };
  });

  test('a list keeps what only the restaurant sees', () async {
    final page = await reviews.list(ReviewFilter.unanswered, page: 0, size: 20);

    expect(server.path, '/api/v1/vendor/reviews');
    expect(server.queryParameters, {'answered': false, 'page': 0, 'size': 20});
    final found = page.items.single;
    expect((found.review.rating, found.locationName, found.hidden, found.reported), (4, 'Badala', true, true));
    expect(page.hasMore, isFalse);
  });

  test('all reviews are asked without a filter', () async {
    await reviews.list(ReviewFilter.all, page: 1, size: 20);

    expect(server.queryParameters, {'page': 1, 'size': 20});
  });

  test('the summary gives the average and the number of reviews', () async {
    final summary = await reviews.summary();

    expect((summary.average, summary.count, summary.countFor(5)), (4.6, 12, 8));
  });

  test('a reply and a report go to the review', () async {
    server.nextResponse = {'body': 'Merci', 'repliedAt': '2026-12-29T12:00:00Z'};
    final reply = await reviews.reply('r1', 'Merci');
    expect((server.method, server.path), ('PUT', '/api/v1/vendor/reviews/r1/reply'));
    expect(server.body, {'body': 'Merci'});
    expect(reply.body, 'Merci');

    await reviews.report('r1', ReviewReportReason.fake);
    expect((server.method, server.path), ('POST', '/api/v1/vendor/reviews/r1/report'));
    expect(server.body, {'reason': 'FAKE'});
  });
}
