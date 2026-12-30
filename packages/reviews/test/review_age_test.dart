import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/review_test_app.dart';

final _now = DateTime.utc(2026, 10, 4, 12);

Future<String> _describe(WidgetTester tester, Duration age, {String locale = 'fr'}) async {
  await tester.pumpWidget(reviewTestApp(const SizedBox(), locale: locale));
  return ReviewStrings.of(tester.element(find.byType(SizedBox).first)).age(_now.subtract(age), _now);
}

void main() {
  testWidgets('anything under a day is today', (tester) async {
    expect(await _describe(tester, const Duration(hours: 5)), "Aujourd'hui");
    expect(await _describe(tester, Duration.zero), "Aujourd'hui");
  });

  testWidgets('a future date is treated as today', (tester) async {
    expect(await _describe(tester, const Duration(hours: -3)), "Aujourd'hui");
  });

  testWidgets('days under a week are counted in days', (tester) async {
    expect(await _describe(tester, const Duration(days: 1)), 'Il y a 1 jour');
    expect(await _describe(tester, const Duration(days: 2)), 'Il y a 2 jours');
    expect(await _describe(tester, const Duration(days: 6)), 'Il y a 6 jours');
  });

  testWidgets('weeks under a month are counted in weeks', (tester) async {
    expect(await _describe(tester, const Duration(days: 7)), 'Il y a 1 semaine');
    expect(await _describe(tester, const Duration(days: 20)), 'Il y a 2 semaines');
  });

  testWidgets('months under a year are counted in months', (tester) async {
    expect(await _describe(tester, const Duration(days: 30)), 'Il y a 1 mois');
    expect(await _describe(tester, const Duration(days: 200)), 'Il y a 6 mois');
  });

  testWidgets('years are counted in years', (tester) async {
    expect(await _describe(tester, const Duration(days: 365)), 'Il y a 1 an');
    expect(await _describe(tester, const Duration(days: 800)), 'Il y a 2 ans');
  });

  testWidgets('speaks English when the app does', (tester) async {
    expect(await _describe(tester, const Duration(days: 2), locale: 'en'), '2 days ago');
  });
}
