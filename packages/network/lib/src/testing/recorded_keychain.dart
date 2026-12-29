import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordedKeychain extends Fake implements FlutterSecureStorage {
  final Map<String, String> values = {};
  final Map<String, String> accessibility = {};
  bool locked = false;
  int writes = 0;

  void put(String key, String value, {String level = 'unlocked'}) {
    values[key] = value;
    accessibility[key] = level;
  }

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _requireReadable(key);
    return values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _requireReadable(key);
    writes++;
    put(key, value!, level: _levelOf(iOptions));
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (accessibility[key] != _levelOf(iOptions)) return;
    values.remove(key);
    accessibility.remove(key);
  }

  static String _levelOf(IOSOptions? options) => (options ?? IOSOptions.defaultOptions).toMap()['accessibility']!;

  void _requireReadable(String key) {
    if (locked && accessibility[key] == 'unlocked') throw PlatformException(code: 'locked');
  }
}
