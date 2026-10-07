import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/config/env_config.dart';
import 'core/providers/env_config_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final envConfig = EnvConfig.fromDartDefines();

  runApp(
    ProviderScope(
      overrides: [envConfigProvider.overrideWithValue(envConfig)],
      child: const CustomerApp(),
    ),
  );
}
