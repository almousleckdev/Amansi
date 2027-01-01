import 'dart:typed_data';

abstract interface class DocumentPrinter {
  Future<Uint8List> pictureOf(Uint8List document, int page);

  Future<void> print(Uint8List document, String name);

  Future<bool> save(Uint8List document, String name);

  Future<void> share(Uint8List document, String name);
}
