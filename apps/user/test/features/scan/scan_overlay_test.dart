import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/scan/presentation/widgets/scan_frame.dart';
import 'package:user_app/features/scan/presentation/widgets/scan_overlay.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  Future<void> show(WidgetTester tester, {bool? lightIsOn, bool hasRead = false, VoidCallback? onLight}) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ScanOverlay(hasRead: hasRead, lightIsOn: lightIsOn, onLight: onLight ?? () {}),
          ),
        ),
      );

  testWidgets('the light button asks for the light and turns yellow when it is on', (tester) async {
    var taps = 0;
    await show(tester, lightIsOn: false, onLight: () => taps++);
    AmansiCircleButton button() => tester.widget(find.byKey(ScanOverlay.lightKey));
    expect(button().tooltip, 'Allumer la lumière');
    await tester.tap(find.byKey(ScanOverlay.lightKey));
    expect(taps, 1);

    await show(tester, lightIsOn: true);
    expect(button().tooltip, 'Éteindre la lumière');
    expect(button().backgroundColor, AmansiColors.accent);
  }, variant: phones);

  testWidgets('a phone without a light has no button', (tester) async {
    await show(tester);
    expect(find.byKey(ScanOverlay.lightKey), findsNothing);
  });

  testWidgets('the frame is white, and green once a code is read', (tester) async {
    await show(tester);
    expect(tester.widget<ScanFrame>(find.byType(ScanFrame)).color, AmansiColors.surface);
    await show(tester, hasRead: true);
    expect(tester.widget<ScanFrame>(find.byType(ScanFrame)).color, AmansiColors.success);
  });
}
