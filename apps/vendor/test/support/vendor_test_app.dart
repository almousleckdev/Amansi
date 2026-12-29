import 'package:amansi_network/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/app/app.dart';
import 'package:vendor_app/core/config/env_config.dart';
import 'package:vendor_app/core/providers/env_config_provider.dart';
import 'package:vendor_app/core/providers/link_opener_provider.dart';
import 'package:vendor_app/core/providers/network_providers.dart';

import 'fake_vendor_account_repository.dart';
import 'fake_vendor_auth_repository.dart';

class VendorTestApp {
  VendorTestApp({bool signedIn = false})
    : tokens = signedIn ? FakeAuthTokenStore(accessToken: 'access', refreshToken: 'refresh') : FakeAuthTokenStore();

  final FakeAuthTokenStore tokens;
  final FakeVendorAuthRepository auth = FakeVendorAuthRepository();
  final FakeVendorAccountRepository account = FakeVendorAccountRepository();
  final List<Uri> openedLinks = [];

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          envConfigProvider.overrideWithValue(const EnvConfig(apiBaseUrl: 'http://localhost:8080')),
          authTokenStoreProvider.overrideWithValue(tokens),
          vendorAuthRepositoryProvider.overrideWithValue(auth),
          vendorAccountRepositoryProvider.overrideWithValue(account),
          linkOpenerProvider.overrideWithValue((uri) async {
            openedLinks.add(uri);
            return true;
          }),
        ],
        child: const VendorApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
}
