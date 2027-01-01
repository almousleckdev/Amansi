import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'card_size.dart';
import 'restaurant_name_picture.dart';
import 'table_card.dart';

Future<Uint8List> buildCardsDocument({
  required String restaurant,
  required List<TableCard> cards,
  required CardSize size,
}) async {
  const margin = 10 * PdfPageFormat.mm;
  const page = PdfPageFormat.a4;
  final width = (page.width - 2 * margin) / size.cardsAcross;
  final height = (page.height - 2 * margin) / size.cardsAcross;
  final name = pw.MemoryImage(await restaurantNamePicture(restaurant));

  pw.Widget drawn(TableCard card) => pw.Container(
    width: width,
    height: height,
    padding: pw.EdgeInsets.all(width * 0.07),
    decoration: size == CardSize.large
        ? null
        : pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey500, width: 0.5, style: pw.BorderStyle.dashed),
          ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
      children: [
        pw.SizedBox(width: width * 0.86, height: height * 0.14, child: pw.Image(name)),
        pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(errorCorrectLevel: pw.BarcodeQRCorrectionLevel.quartile),
          data: card.link,
          width: width * 0.76,
          height: width * 0.76,
          drawText: false,
        ),
        pw.Text(
          card.label,
          style: pw.TextStyle(fontSize: width * 0.1, fontWeight: pw.FontWeight.bold),
        ),
      ],
    ),
  );

  final document = pw.Document(title: restaurant);
  for (var start = 0; start < cards.length; start += size.perPage) {
    final onPage = cards.skip(start).take(size.perPage);
    document.addPage(
      pw.Page(
        pageTheme: pw.PageTheme(
          pageFormat: page,
          margin: const pw.EdgeInsets.all(margin),
          buildBackground: (_) => pw.FullPage(ignoreMargins: true, child: pw.Container(color: PdfColors.white)),
        ),
        build: (_) => pw.Wrap(children: [for (final card in onPage) drawn(card)]),
      ),
    );
  }
  return document.save();
}
