import 'dart:typed_data';
import 'dart:ui' as ui;

class HeadingPointerImage {
  const HeadingPointerImage._();

  static Future<Uint8List> render({required double size, required ui.Color color, required ui.Color outline}) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final center = size / 2;
    final halfBase = size * 0.085;
    final base = size * 0.135;
    final path = ui.Path()
      ..moveTo(center, size * 0.02)
      ..lineTo(center + halfBase, base)
      ..quadraticBezierTo(center, base * 0.78, center - halfBase, base)
      ..close();
    canvas
      ..drawPath(
        path,
        ui.Paint()
          ..color = outline
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = size * 0.026
          ..strokeJoin = ui.StrokeJoin.round,
      )
      ..drawPath(path, ui.Paint()..color = color);
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.round(), size.round());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    return data!.buffer.asUint8List();
  }
}
