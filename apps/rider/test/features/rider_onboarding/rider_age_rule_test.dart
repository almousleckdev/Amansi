import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/rider_onboarding/data/rider_age_rule.dart';

void main() {
  final today = DateTime(2026, 12, 29, 15);

  test('someone turning 18 today is old enough', () {
    expect(RiderAgeRule.isOldEnough(DateTime(2008, 12, 29), today), isTrue);
  });

  test('someone turning 18 tomorrow is not', () {
    expect(RiderAgeRule.isOldEnough(DateTime(2008, 12, 30), today), isFalse);
  });
}
