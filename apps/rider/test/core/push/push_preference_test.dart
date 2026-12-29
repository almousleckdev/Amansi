import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rider_app/core/push/push_preference.dart';

void main() {
  test('notifications are on until the rider turns them off', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(pushPreferenceProvider.future), isTrue);
  });

  test('the choice is saved and survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    addTearDown(first.dispose);
    await first.read(pushPreferenceProvider.future);

    await first.read(pushPreferenceProvider.notifier).setEnabled(false);

    final restarted = ProviderContainer();
    addTearDown(restarted.dispose);
    expect(await restarted.read(pushPreferenceProvider.future), isFalse);
  });

  test('the choice made in an older version of the app is kept', () async {
    SharedPreferences.setMockInitialValues({'amansi.driver.push.enabled': false});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(pushPreferenceProvider.future), isFalse);
  });
}
