import 'package:flutter/widgets.dart';
import 'package:qr_flutter/qr_flutter.dart';

class AmansiQrCode extends StatelessWidget {
  const AmansiQrCode({super.key, required this.data, required this.size, this.hasLogoOnTop = false});

  static const _ink = Color(0xFF111111);

  final String data;
  final double size;
  final bool hasLogoOnTop;

  @override
  Widget build(BuildContext context) => QrImageView(
    data: data,
    size: size,
    padding: hasLogoOnTop ? const EdgeInsets.all(10) : EdgeInsets.zero,
    backgroundColor: const Color(0xFFFFFFFF),
    errorCorrectionLevel: hasLogoOnTop ? QrErrorCorrectLevel.H : QrErrorCorrectLevel.M,
    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: _ink),
    dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: _ink),
  );
}
