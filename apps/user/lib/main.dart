import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/config/env_config.dart';
import 'core/providers/env_config_provider.dart';

void main() {
  final envConfig = EnvConfig.fromDartDefines();
  runApp(
    ProviderScope(
      overrides: [envConfigProvider.overrideWithValue(envConfig)],
      child: const CustomerApp(),
    ),
  );
}
