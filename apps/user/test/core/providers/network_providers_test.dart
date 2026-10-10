import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/auth_interceptor.dart';
import 'package:user_app/core/providers/network_providers.dart';

void main() {
  test('apiClientProvider attaches exactly one AuthInterceptor', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final client = container.read(apiClientProvider);

    expect(client.dio.interceptors.whereType<AuthInterceptor>().length, 1);
  });
}
