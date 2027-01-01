import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  for (final (hasLogo, correction) in [(true, QrErrorCorrectLevel.H), (false, QrErrorCorrectLevel.M)]) {
    testWidgets('a code ${hasLogo ? 'under a logo' : 'alone'} stays readable', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AmansiQrCode(data: 'https://naddinaexpress.com/t/a', size: 120, hasLogoOnTop: hasLogo),
          ),
        ),
      );
      expect(tester.getSize(find.byType(AmansiQrCode)), const Size.square(120));
      final drawn = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(drawn.errorCorrectionLevel, correction);
      expect(drawn.backgroundColor, const Color(0xFFFFFFFF));
      expect(drawn.eyeStyle.color, isNot(drawn.backgroundColor));
    });
  }
}
