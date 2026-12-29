import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PushPreferenceNotifier extends AsyncNotifier<bool> {
  PushPreferenceNotifier({required this.storageKey});

  final String storageKey;

  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(storageKey) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(storageKey, enabled);
    state = AsyncData(enabled);
  }
}
