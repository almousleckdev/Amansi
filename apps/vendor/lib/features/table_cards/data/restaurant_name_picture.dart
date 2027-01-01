import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

const _width = 1200.0;

Future<Uint8List> restaurantNamePicture(String name) async {
  final text = TextPainter(
    text: TextSpan(
      text: name,
      style: const TextStyle(fontSize: 130, height: 1.15, fontWeight: FontWeight.w700, color: Color(0xFF000000)),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    maxLines: 2,
    ellipsis: '…',
  )..layout(minWidth: _width, maxWidth: _width);
  final recorder = ui.PictureRecorder();
  text.paint(ui.Canvas(recorder), Offset.zero);
  final picture = recorder.endRecording();
  final image = await picture.toImage(_width.ceil(), text.height.ceil());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  text.dispose();
  return bytes!.buffer.asUint8List();
}
