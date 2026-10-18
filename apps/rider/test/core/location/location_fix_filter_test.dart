import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/location/location_fix_filter.dart';

import '../../support/fake_location_service.dart';

void main() {
  test('a fix within 50 meters is accepted', () {
    expect(LocationFixFilter.accepts(fixAt(12.6, -8.0, accuracy: 50), relaxed: false), isTrue);
    expect(LocationFixFilter.accepts(fixAt(12.6, -8.0, accuracy: 3), relaxed: false), isTrue);
  });

  test('a fix worse than 50 meters is dropped unless the filter is relaxed', () {
    expect(LocationFixFilter.accepts(fixAt(12.6, -8.0, accuracy: 50.1), relaxed: false), isFalse);
    expect(LocationFixFilter.accepts(fixAt(12.6, -8.0, accuracy: 300), relaxed: false), isFalse);
  });

  test('a relaxed filter lets through a fix as poor as 100 meters', () {
    expect(LocationFixFilter.accepts(fixAt(12.6, -8.0, accuracy: 100), relaxed: true), isTrue);
    expect(LocationFixFilter.accepts(fixAt(12.6, -8.0, accuracy: 100.1), relaxed: true), isFalse);
  });

  test('a fix without a usable accuracy is dropped', () {
    expect(LocationFixFilter.accepts(fixAt(12.6, -8.0, accuracy: 0), relaxed: true), isFalse);
    expect(LocationFixFilter.accepts(fixAt(12.6, -8.0, accuracy: -1), relaxed: false), isFalse);
  });
}
