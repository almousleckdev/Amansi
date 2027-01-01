import 'dart:typed_data';

import 'card_size.dart';
import 'table_card.dart';

typedef CardsDocumentBuilder =
    Future<Uint8List> Function({required String restaurant, required List<TableCard> cards, required CardSize size});
