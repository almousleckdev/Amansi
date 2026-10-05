import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/config/env_config.dart';
import 'core/providers/env_config_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final envConfig = EnvConfig.fromDartDefines();
  runApp(ProviderScope(overrides: [envConfigProvider.overrideWithValue(envConfig)], child: const RiderApp()));
}
