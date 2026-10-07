import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

class CircularMarkerImage {
  const CircularMarkerImage._();

  static const _decodeWidth = 512;
  static const _borderWidth = 4.0;

  static Future<Uint8List> render(
    ByteData source, {
    required double size,
    required Color borderColor,
    double cropFraction = 1,
  }) async {
    final codec = await ui.instantiateImageCodec(source.buffer.asUint8List(), targetWidth: _decodeWidth);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final side = image.width * cropFraction;
    final cropOrigin = (image.width - side) / 2;
    final crop = Rect.fromLTWH(cropOrigin, (image.height - side) / 2, side, side);
    final center = Offset(size / 2, size / 2);
    final radius = size / 2;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFFFFFFF));
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius - _borderWidth)));
    canvas.drawImageRect(image, crop, Rect.fromLTWH(0, 0, size, size), Paint()..filterQuality = FilterQuality.high);
    canvas.restore();
    canvas.drawCircle(
      center,
      radius - _borderWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _borderWidth
        ..color = borderColor,
    );
    final rendered = await recorder.endRecording().toImage(size.round(), size.round());
    final bytes = await rendered.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }
}
