import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationDisclosureController extends AsyncNotifier<bool> {
  static const _key = 'amansi.driver.location_disclosure_accepted';

  @override
  Future<bool> build() async => (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  Future<void> accept() async {
    state = const AsyncData(true);
    await (await SharedPreferences.getInstance()).setBool(_key, true);
  }
}

final locationDisclosureProvider = AsyncNotifierProvider<LocationDisclosureController, bool>(
  LocationDisclosureController.new,
);
