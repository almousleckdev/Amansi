import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/platform/external_actions.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/orders/presentation/providers/tracking_map_builder_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../cart/support/fakes.dart';
import '../../checkout/support/fakes.dart';
import 'order_fakes.dart';

class OrdersHarness {
  OrdersHarness({
    FakeOrderRepository? orders,
    FakeDeliveryTrackingRepository? tracking,
    FakeCartRepository? cart,
    ExternalActions? actions,
  }) : orders = orders ?? FakeOrderRepository(),
       tracking = tracking ?? FakeDeliveryTrackingRepository(),
       cart = cart ?? FakeCartRepository(),
       actions = actions;

  final FakeOrderRepository orders;
  final FakeDeliveryTrackingRepository tracking;
  final FakeCartRepository cart;
  final ExternalActions? actions;
  final RecordingTrackingMap map = RecordingTrackingMap();

  Widget app(Widget home, {TargetPlatform? platform}) {
    return ProviderScope(
      overrides: [
        envConfigProvider.overrideWithValue(
          const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-key'),
        ),
        orderRepositoryProvider.overrideWithValue(orders),
        deliveryTrackingRepositoryProvider.overrideWithValue(tracking),
        cartRepositoryProvider.overrideWithValue(cart),
        trackingMapBuilderProvider.overrideWithValue(map.build),
        if (actions != null) externalActionsProvider.overrideWithValue(actions!),
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: home,
      ),
    );
  }
}
