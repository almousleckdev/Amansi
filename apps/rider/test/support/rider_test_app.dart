import 'package:amansi_calls/testing.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_push/testing.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rider_app/core/network/auth_token_store.dart';
import 'package:rider_app/core/providers/app_foreground_provider.dart';
import 'package:rider_app/core/providers/app_resume_provider.dart';
import 'package:rider_app/core/providers/driver_map_builder_provider.dart';
import 'package:rider_app/core/providers/external_actions_provider.dart';
import 'package:rider_app/core/providers/location_service_provider.dart';
import 'package:rider_app/core/providers/network_providers.dart';
import 'package:rider_app/core/push/alert_presenter_provider.dart';
import 'package:rider_app/core/push/push_gateway_provider.dart';
import 'package:rider_app/core/push/push_token_api_provider.dart';
import 'package:rider_app/core/time/clock_provider.dart';
import 'package:rider_app/l10n/generated/app_localizations.dart';

import 'chat_test_overrides.dart';
import 'fake_auth_token_store.dart';
import 'fake_dispatch_repository.dart';
import 'fake_earnings_repository.dart';
import 'fake_notifications_repository.dart';
import 'fake_profile_repository.dart';
import 'fake_support_repository.dart';
import 'fake_driver_map.dart';
import 'fake_external_actions.dart';
import 'fake_location_service.dart';

final DateTime testNow = DateTime.utc(2026, 9, 26, 12);

class RiderTestApp {
  RiderTestApp({this.platform = TargetPlatform.android, this.locale = const Locale('fr')});

  final TargetPlatform platform;
  final Locale locale;
  final FakeDispatchRepository repository = FakeDispatchRepository();
  final FakeEarningsRepository earnings = FakeEarningsRepository();
  final FakeProfileRepository profile = FakeProfileRepository();
  final FakeNotificationsRepository notifications = FakeNotificationsRepository();
  final FakeSupportRepository support = FakeSupportRepository();
  final FakeLocationService location = FakeLocationService();
  final StreamController<void> resumes = StreamController<void>.broadcast();
  bool inForeground = true;
  DateTime now = testNow;
  final FakeExternalActions external = FakeExternalActions();
  final FakeChatApi chatApi = FakeChatApi();
  final FakeCallApi callApi = FakeCallApi();
  final FakeChatSocket chatSocket = FakeChatSocket();
  final FakePushGateway pushGateway = FakePushGateway();
  final FakePushTokenApi pushApi = FakePushTokenApi();
  final FakeAlertPresenter alerts = FakeAlertPresenter();
  final AuthTokenStore tokenStore = FakeAuthTokenStore(accessToken: 'access', refreshToken: 'refresh');

  List<Override> get overrides => [
    ...chatTestOverrides(api: chatApi, socket: chatSocket),
    ...callTestOverrides(api: callApi),
    dispatchRepositoryProvider.overrideWithValue(repository),
    earningsRepositoryProvider.overrideWithValue(earnings),
    profileRepositoryProvider.overrideWithValue(profile),
    notificationsRepositoryProvider.overrideWithValue(notifications),
    supportRepositoryProvider.overrideWithValue(support),
    locationServiceProvider.overrideWithValue(location),
    appResumeProvider.overrideWithValue(resumes.stream),
    appInForegroundProvider.overrideWithValue(() => inForeground),
    externalActionsProvider.overrideWithValue(external),
    driverMapBuilderProvider.overrideWithValue(fakeDriverMap),
    authTokenStoreProvider.overrideWithValue(tokenStore),
    alertPresenterProvider.overrideWithValue(alerts),
    pushGatewayProvider.overrideWithValue(pushGateway),
    pushTokenApiProvider.overrideWithValue(pushApi),
    clockProvider.overrideWithValue(() => now),
  ];

  ProviderContainer container() {
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    return container;
  }

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    Size surface = const Size(1170, 3600),
    List<Override> extraOverrides = const [],
    Map<String, Object> preferences = const {},
  }) async {
    renderedMaps.clear();
    SharedPreferences.setMockInitialValues({
      'amansi.driver.location_disclosure_accepted': true,
      'amansi.driver.battery_advice_shown': true,
      ...preferences,
    });
    await initializeDateFormatting();
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...overrides, ...extraOverrides],
        child: MaterialApp(
          theme: ThemeData(platform: platform),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }
}
