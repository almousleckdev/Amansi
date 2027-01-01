import 'dart:convert';
import 'dart:typed_data';

import 'package:vendor_app/features/table_cards/data/card_size.dart';
import 'package:vendor_app/features/table_cards/data/document_printer.dart';
import 'package:vendor_app/features/table_cards/data/table_card.dart';

class FakeDocumentPrinter implements DocumentPrinter {
  static final _dot = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  );

  final List<String> sent = [];
  final Set<int> pagesDrawn = {};
  Exception? failure;
  bool photosAllowed = true;
  String? restaurant;
  List<TableCard> cards = const [];
  CardSize? size;

  Future<Uint8List> build({required String restaurant, required List<TableCard> cards, required CardSize size}) async {
    this.restaurant = restaurant;
    this.cards = cards;
    this.size = size;
    return Uint8List.fromList([1, 2, 3]);
  }

  void _send(String how, String name) {
    if (failure case final failure?) throw failure;
    sent.add('$how $name');
  }

  @override
  Future<Uint8List> pictureOf(Uint8List document, int page) async {
    pagesDrawn.add(page);
    return _dot;
  }

  @override
  Future<void> print(Uint8List document, String name) async => _send('print', name);

  @override
  Future<bool> save(Uint8List document, String name) async {
    if (photosAllowed) _send('save', name);
    return photosAllowed;
  }

  @override
  Future<void> share(Uint8List document, String name) async => _send('share', name);
}
