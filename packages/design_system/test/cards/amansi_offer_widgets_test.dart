import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  testWidgets('a price shows the former amount crossed out', (tester) async {
    await _pump(tester, const AmansiPrice(amount: '5 200', symbol: 'FCFA', formerAmount: '6 500'));

    final text = tester.widget<RichText>(find.byType(RichText).last).text;
    expect(text.toPlainText(), '5 200 FCFA  6 500');
    TextStyle? former;
    text.visitChildren((span) {
      if (span is TextSpan && span.text == '6 500') former = span.style;
      return true;
    });
    expect(former?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('an image has a tag only when one is given', (tester) async {
    await _pump(tester, const AmansiTaggedImage(url: null, size: 90, tag: '-20 %'));
    expect(find.text('-20 %'), findsOneWidget);

    await _pump(tester, const AmansiTaggedImage(url: null, size: 90));
    expect(find.byType(AmansiTag), findsNothing);
  });

  testWidgets('a long tag stays inside a small image', (tester) async {
    await _pump(tester, const AmansiTaggedImage(url: null, size: 52, tag: '-1 000 000 FCFA'));

    expect(tester.getSize(find.byType(AmansiTag)).width, lessThanOrEqualTo(52));
    expect(tester.takeException(), isNull);
  });

  testWidgets('an offer strip shows its title and detail', (tester) async {
    await _pump(tester, const AmansiOfferStrip(title: 'Offer', detail: 'Until 15 January'));

    expect(find.text('Offer'), findsOneWidget);
    expect(find.text('Until 15 January'), findsOneWidget);
  });
}
