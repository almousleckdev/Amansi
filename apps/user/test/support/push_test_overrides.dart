import 'package:amansi_push/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:user_app/core/push/alert_presenter_provider.dart';
import 'package:user_app/core/push/push_gateway_provider.dart';
import 'package:user_app/core/push/push_token_api_provider.dart';

List<Override> pushTestOverrides({FakePushGateway? gateway, FakePushTokenApi? api, FakeAlertPresenter? presenter}) => [
  alertPresenterProvider.overrideWithValue(presenter ?? FakeAlertPresenter()),
  pushGatewayProvider.overrideWithValue(gateway ?? FakePushGateway()),
  pushTokenApiProvider.overrideWithValue(api ?? FakePushTokenApi()),
];
