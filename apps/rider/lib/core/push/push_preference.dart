import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _pushPreferenceKey = 'amansi.driver.push.enabled';

class PushPreferenceNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pushPreferenceKey) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pushPreferenceKey, enabled);
    state = AsyncData(enabled);
  }
}

final pushPreferenceProvider = AsyncNotifierProvider<PushPreferenceNotifier, bool>(PushPreferenceNotifier.new);
