import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/reviews/data/review_filter.dart';
import 'package:user_app/features/reviews/data/review_repository.dart';

import '../../../support/recording_http_adapter.dart';

void main() {
  test('fetches the reviews of a location with the filter and paging', () async {
    final adapter = RecordingHttpAdapter()
      ..nextResponse = {
        'summary': {
          'average': 5.0,
          'count': 1,
          'distribution': {'5': 1},
        },
        'reviews': {
          'items': [
            {'id': 'r-1', 'reviewerName': 'Awa T.', 'rating': 5, 'comment': 'Top', 'createdAt': '2026-10-02T10:00:00Z'},
          ],
          'page': 0,
          'size': 20,
          'total': 1,
        },
      };
    final repository = ReviewRepository(adapter.client);

    final result = await repository.fetch('loc-1', ReviewFilter.positive);

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/storefront/locations/loc-1/reviews');
    expect(adapter.queryParameters, {'filter': 'POSITIVE', 'page': 0, 'size': 20});
    expect(result.items.single.comment, 'Top');
    expect(result.summary.average, 5.0);
  });
}
