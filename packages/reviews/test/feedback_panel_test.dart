import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<(FeedbackKind, int?, String?)> sent;
  ApiException? failure;

  setUp(() {
    sent = [];
    failure = null;
  });

  Future<void> open(WidgetTester tester, FeedbackKind kind) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  body: FeedbackPanel(
                    kind: kind,
                    describeError: (_, _) => 'No connection',
                    send: ({required kind, rating, message}) async {
                      if (failure case final failure?) throw failure;
                      sent.add((kind, rating, message));
                    },
                  ),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester) async {
    await tester.tap(find.text('Send'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('a problem needs words, is sent once and closes the page', (tester) async {
    await open(tester, FeedbackKind.issue);
    expect(find.byType(AmansiRatingPicker), findsNothing);
    expect(tester.widget<AmansiButton>(find.byType(AmansiButton)).onPressed, isNull);
    await tester.enterText(find.byType(EditableText), '  The map is blank ');
    await tester.pump();
    await send(tester);

    expect(sent, [(FeedbackKind.issue, null, 'The map is blank')]);
    await tester.pump(const Duration(seconds: 10));
    expect(find.byType(FeedbackPanel), findsNothing);
  });

  testWidgets('a rating is asked only for a review', (tester) async {
    await open(tester, FeedbackKind.review);

    expect(find.byType(AmansiRatingPicker), findsOneWidget);
  });

  testWidgets('a failure is explained and keeps what was written', (tester) async {
    failure = const ApiException(kind: ApiErrorKind.network);
    await open(tester, FeedbackKind.improvement);
    await tester.enterText(find.byType(EditableText), 'Dark mode');
    await tester.pump();
    await send(tester);

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });
}
