import 'dart:typed_data';

import '../tokens/amansi_colors.dart';
import 'heading_pointer_image.dart';
import 'marker_picture.dart';

class MovingRiderMarker {
  const MovingRiderMarker({required this.facingRight, required this.facingLeft, required this.pointer});

  static const riderSize = 64.0;
  static const pointerSize = 94.0;
  static const pixelRatio = 3.0;

  final Uint8List facingRight;
  final Uint8List facingLeft;
  final Uint8List pointer;

  static Future<MovingRiderMarker> render(ByteData picture) async {
    final images = await Future.wait([
      MarkerPicture.render(picture, size: riderSize * pixelRatio, mirrored: false),
      MarkerPicture.render(picture, size: riderSize * pixelRatio, mirrored: true),
      HeadingPointerImage.render(
        size: pointerSize * pixelRatio,
        color: AmansiColors.primary,
        outline: AmansiColors.surface,
      ),
    ]);
    return MovingRiderMarker(facingRight: images[0], facingLeft: images[1], pointer: images[2]);
  }

  static bool headsLeft(double? bearing) => bearing != null && bearing > 180 && bearing < 360;
}
