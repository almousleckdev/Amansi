import 'dart:typed_data';

import 'package:printing/printing.dart';

import 'document_printer.dart';

class DeviceDocumentPrinter implements DocumentPrinter {
  const DeviceDocumentPrinter();

  static const _previewDpi = 110.0;

  @override
  Future<Uint8List> pictureOf(Uint8List document, int page) async {
    final picture = await Printing.raster(document, pages: [page], dpi: _previewDpi).first;
    return picture.toPng();
  }

  @override
  Future<void> print(Uint8List document, String name) =>
      Printing.layoutPdf(name: name, onLayout: (_) async => document);

  @override
  Future<void> share(Uint8List document, String name) => Printing.sharePdf(bytes: document, filename: '$name.pdf');
}
