import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/dispatch/presentation/providers/location_problem.dart';

void main() {
  test('the server codes name the problem', () {
    expect(LocationProblem.fromCode('LOCATION_MOCKED'), LocationProblem.mockedLocation);
    expect(LocationProblem.fromCode('LOCATION_CLOCK_SKEW'), LocationProblem.wrongPhoneClock);
  });

  test('any other code names no location problem', () {
    expect(LocationProblem.fromCode('DOMAIN_RULE_VIOLATED'), isNull);
    expect(LocationProblem.fromCode(null), isNull);
    expect(LocationProblem.fromCode(''), isNull);
  });
}
