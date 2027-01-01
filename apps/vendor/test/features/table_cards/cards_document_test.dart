import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/table_cards/data/card_size.dart';
import 'package:vendor_app/features/table_cards/data/cards_document.dart';
import 'package:vendor_app/features/table_cards/data/table_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<TableCard> cards(int count) => [
    for (var number = 1; number <= count; number++)
      TableCard(label: 'Table $number', link: 'https://naddinaexpress.com/t/${'$number'.padLeft(24, '0')}'),
  ];

  for (final (size, count, pages) in [
    (CardSize.large, 3, 3),
    (CardSize.medium, 4, 1),
    (CardSize.medium, 14, 4),
    (CardSize.small, 10, 2),
    (CardSize.small, 0, 0),
  ]) {
    test('$count cards of size ${size.name} need $pages pages', () {
      expect(size.pagesFor(count), pages);
    });
  }

  testWidgets('the PDF has the pages announced, for any restaurant name', (tester) async {
    for (final size in CardSize.values) {
      final document = await tester.runAsync(
        () => buildCardsDocument(restaurant: 'Chez Ɲɛnɛ & Fils, Hamdallaye ACI 2000', cards: cards(10), size: size),
      );
      final text = latin1.decode(document!);
      expect(text, startsWith('%PDF'));
      expect(RegExp(r'/Type\s*/Page\b').allMatches(text), hasLength(size.pagesFor(10)), reason: size.name);
    }
  });
}
