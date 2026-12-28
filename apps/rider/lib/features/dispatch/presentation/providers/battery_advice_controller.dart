import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BatteryAdviceController extends AsyncNotifier<bool> {
  static const _key = 'amansi.driver.battery_advice_shown';

  @override
  Future<bool> build() async => (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  Future<void> markShown() async {
    state = const AsyncData(true);
    await (await SharedPreferences.getInstance()).setBool(_key, true);
  }
}

final batteryAdviceProvider = AsyncNotifierProvider<BatteryAdviceController, bool>(BatteryAdviceController.new);
