import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'scan_overlay.dart';

class CameraCodeScanner extends StatefulWidget {
  const CameraCodeScanner({super.key, required this.onCode, required this.onUnavailable, required this.hasRead});

  final ValueChanged<String> onCode;
  final Widget Function(String message) onUnavailable;
  final bool hasRead;

  @override
  State<CameraCodeScanner> createState() => _CameraCodeScannerState();
}

class _CameraCodeScannerState extends State<CameraCodeScanner> {
  final MobileScannerController _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        widget.onCode(value);
        return;
      }
    }
  }

  static bool? _lightIsOn(TorchState state) => switch (state) {
    TorchState.unavailable => null,
    TorchState.on => true,
    TorchState.off || TorchState.auto => false,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MobileScanner(
      controller: _controller,
      onDetect: _onDetect,
      overlayBuilder: (_, _) => ValueListenableBuilder(
        valueListenable: _controller,
        builder: (_, camera, _) => ScanOverlay(
          hasRead: widget.hasRead,
          lightIsOn: _lightIsOn(camera.torchState),
          onLight: _controller.toggleTorch,
        ),
      ),
      errorBuilder: (context, error) => widget.onUnavailable(
        error.errorCode == MobileScannerErrorCode.permissionDenied ? l10n.scanCameraDenied : l10n.scanCameraUnavailable,
      ),
    );
  }
}
