import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_realtime/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:user_app/core/config/customer_env_config.dart';
import 'package:user_app/core/platform/sharing_actions.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../cart/support/fakes.dart';
import '../../checkout/support/fakes.dart';
import 'order_fakes.dart';

class OrdersHarness {
  OrdersHarness({
    FakeOrderRepository? orders,
    FakeDeliveryTrackingRepository? tracking,
    FakeOrderReviewRepository? reviews,
    FakePaymentRepository? payments,
    FakeCartRepository? cart,
    this.actions,
  }) : orders = orders ?? FakeOrderRepository(),
       tracking = tracking ?? FakeDeliveryTrackingRepository(),
       reviews = reviews ?? FakeOrderReviewRepository(),
       payments = payments ?? FakePaymentRepository(),
       cart = cart ?? FakeCartRepository();

  final FakeOrderRepository orders;
  final FakeDeliveryTrackingRepository tracking;
  final FakeOrderReviewRepository reviews;
  final FakePaymentRepository payments;
  final FakeCartRepository cart;
  final SharingActions? actions;
  final RecordingTrackingMap map = RecordingTrackingMap();
  final Map<String, FakeTopicConnection> riderConnections = {};

  FakeTopicConnection riderConnection(String deliveryId) =>
      riderConnections.putIfAbsent(deliveryId, FakeTopicConnection.new);

  Widget app(Widget home, {TargetPlatform? platform, List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: [
        isSignedInProvider.overrideWithValue(true),
        envConfigProvider.overrideWithValue(
          const CustomerEnvConfig(apiBaseUrl: 'http://localhost:8080', placesApiKey: 'test-key'),
        ),
        orderRepositoryProvider.overrideWithValue(orders),
        deliveryTrackingRepositoryProvider.overrideWithValue(tracking),
        orderReviewRepositoryProvider.overrideWithValue(reviews),
        paymentRepositoryProvider.overrideWithValue(payments),
        cartRepositoryProvider.overrideWithValue(cart),
        trackingMapBuilderProvider.overrideWithValue(map.build),
        riderTopicConnectionProvider.overrideWith((ref, deliveryId) => riderConnection(deliveryId)),
        if (actions != null) externalActionsProvider.overrideWithValue(actions!),
        ...overrides,
      ],
      child: MaterialApp(
        theme: AmansiTheme.material().copyWith(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: home,
      ),
    );
  }
}
