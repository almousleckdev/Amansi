import 'dart:typed_data';
import 'dart:ui' as ui;

class MarkerPicture {
  const MarkerPicture._();

  static Future<Uint8List> render(ByteData source, {required double size, required bool mirrored}) async {
    final codec = await ui.instantiateImageCodec(source.buffer.asUint8List(source.offsetInBytes, source.lengthInBytes));
    final image = (await codec.getNextFrame()).image;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    if (mirrored) {
      canvas
        ..translate(size, 0)
        ..scale(-1, 1);
    }
    canvas.drawImageRect(
      image,
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      ui.Rect.fromLTWH(0, 0, size, size),
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
    final picture = recorder.endRecording();
    final rendered = await picture.toImage(size.round(), size.round());
    final bytes = await rendered.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    rendered.dispose();
    return bytes!.buffer.asUint8List();
  }
}
