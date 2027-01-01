import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/presentation/vendor_account_provider.dart';
import '../data/card_size.dart';
import '../data/table_card.dart';
import 'providers/cards_document_builder_provider.dart';

Future<Uint8List> cardsDocumentFor(WidgetRef ref, {required List<TableCard> cards, required CardSize size}) async {
  final account = await ref.read(vendorAccountProvider.future);
  return ref.read(cardsDocumentBuilderProvider)(restaurant: account.businessName, cards: cards, size: size);
}
