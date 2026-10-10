import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../l10n/generated/app_localizations.dart';

class InvitationQrCard extends StatelessWidget {
  const InvitationQrCard({super.key, required this.link, required this.repaintKey, required this.footer});

  static const qrKey = Key('invitation_qr');
  static const cardKey = Key('invitation_qr_card');
  static const logoKey = Key('invitation_qr_logo');
  static const qrSize = 190.0;
  static const logoPlateSize = 48.0;

  final String link;
  final GlobalKey repaintKey;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RepaintBoundary(
      key: repaintKey,
      child: Container(
        key: cardKey,
        padding: const EdgeInsets.all(AmansiSpacing.l),
        decoration: BoxDecoration(color: AmansiColors.invitationRed, borderRadius: BorderRadius.circular(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AmansiSpacing.m),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  QrImageView(
                    key: qrKey,
                    data: link,
                    size: qrSize,
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.H,
                    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF111111)),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFF111111),
                    ),
                  ),
                  Container(
                    key: logoKey,
                    width: logoPlateSize,
                    height: logoPlateSize,
                    padding: const EdgeInsets.all(AmansiSpacing.xs),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: const AmansiLogo(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              l10n.inviteQrTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              l10n.inviteQrSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12),
            ),
            const SizedBox(height: AmansiSpacing.s),
            footer,
          ],
        ),
      ),
    );
  }
}
