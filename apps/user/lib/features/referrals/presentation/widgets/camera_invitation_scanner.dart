import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../l10n/generated/app_localizations.dart';

class CameraInvitationScanner extends StatefulWidget {
  const CameraInvitationScanner({super.key, required this.onCode, required this.onUnavailable});

  final ValueChanged<String> onCode;
  final Widget Function(String message) onUnavailable;

  @override
  State<CameraInvitationScanner> createState() => _CameraInvitationScannerState();
}

class _CameraInvitationScannerState extends State<CameraInvitationScanner> {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MobileScanner(
      controller: _controller,
      onDetect: _onDetect,
      errorBuilder: (context, error) => widget.onUnavailable(
        error.errorCode == MobileScannerErrorCode.permissionDenied ? l10n.scanCameraDenied : l10n.scanCameraUnavailable,
      ),
    );
  }
}
