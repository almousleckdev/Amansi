import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/dispatch/data/delivery_dto.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/arrival_photo_camera_provider.dart';
import 'package:rider_app/features/dispatch/presentation/screens/active_delivery_screen.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/rider_test_app.dart';

void main() {
  const proofAction = 'Arrivé, confirmer avec une preuve';
  late RiderTestApp app;

  setUp(() {
    app = RiderTestApp();
    app.repository.presenceState = PresenceDto.fromJson(presenceJson(availability: 'ON_DELIVERY'));
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, String status, {ArrivalPhotoCamera? camera}) async {
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson(status: status));
    await app.pump(
      tester,
      const ActiveDeliveryScreen(),
      extraOverrides: [arrivalPhotoCameraProvider.overrideWithValue(camera ?? () async => '/tmp/door.jpg')],
    );
    await settle(tester);
  }

  Future<void> refuse(WidgetTester tester, String action, String code) async {
    app.repository.failNextWith = ApiException(kind: ApiErrorKind.conflict, code: code);
    await tester.tap(find.text(action));
    await settle(tester);
  }

  AmansiButton confirmButton(WidgetTester tester) =>
      tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Confirmer'));

  for (final code in ['NOT_AT_DROPOFF', 'LOCATION_UNAVAILABLE']) {
    testWidgets('the proof button appears only once the arrival is refused with $code', (tester) async {
      await open(tester, 'EN_ROUTE_TO_CUSTOMER');
      expect(find.text(proofAction), findsNothing);

      await refuse(tester, 'Arrivé chez le client', code);

      expect(find.text(proofAction), findsOneWidget);
    });
  }

  testWidgets('a refused arrival at the restaurant offers no proof', (tester) async {
    await open(tester, 'EN_ROUTE_TO_VENDOR');

    await refuse(tester, 'Arrivé au restaurant', 'NOT_AT_PICKUP');

    expect(find.text(proofAction), findsNothing);
  });

  testWidgets('the photo and the code are both needed, then the delivery is finished', (tester) async {
    await open(tester, 'EN_ROUTE_TO_CUSTOMER');
    await refuse(tester, 'Arrivé chez le client', 'NOT_AT_DROPOFF');
    await tester.tap(find.text(proofAction));
    await settle(tester);

    await tester.enterText(find.byType(EditableText), '4821');
    await tester.pump();
    expect(confirmButton(tester).onPressed, isNull);

    await tester.tap(find.text('Prendre la photo'));
    await settle(tester);
    expect(find.text('Reprendre la photo'), findsOneWidget);
    await tester.tap(find.text('Confirmer'));
    await settle(tester);

    final sent = app.repository.calls.where((call) => call.startsWith('completeWithProof'));
    expect(sent.single, endsWith(':4821:/tmp/door.jpg'));
  });

  testWidgets('a wrong code keeps the photo and shows the error', (tester) async {
    await open(tester, 'EN_ROUTE_TO_CUSTOMER');
    await refuse(tester, 'Arrivé chez le client', 'NOT_AT_DROPOFF');
    await tester.tap(find.text(proofAction));
    await settle(tester);
    await tester.tap(find.text('Prendre la photo'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText), '0000');
    await tester.pump();
    app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'WRONG_DELIVERY_CODE');

    await tester.tap(find.text('Confirmer'));
    await settle(tester);

    expect(find.text('Reprendre la photo'), findsOneWidget);
    expect(confirmButton(tester).onPressed, isNotNull);
    expect(app.repository.delivery, isNotNull);
  });

  testWidgets('a camera that cannot open is explained', (tester) async {
    await open(
      tester,
      'EN_ROUTE_TO_CUSTOMER',
      camera: () async => throw PlatformException(code: 'camera_access_denied'),
    );
    await refuse(tester, 'Arrivé chez le client', 'NOT_AT_DROPOFF');
    await tester.tap(find.text(proofAction));
    await settle(tester);

    await tester.tap(find.text('Prendre la photo'));
    await settle(tester);

    expect(find.textContaining('appareil photo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });
}
