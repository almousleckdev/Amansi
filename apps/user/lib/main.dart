import 'package:amansi_crash/amansi_crash.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/session_host.dart';
import 'core/chat/customer_chat_overrides.dart';
import 'core/config/env_config.dart';
import 'core/providers/env_config_provider.dart';
import 'core/session/session_restarter_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final crashReporter = CrashlyticsReporter();
  await crashReporter.configure(enabled: kReleaseMode);
  CrashReporting.install(crashReporter);

  final envConfig = EnvConfig.fromDartDefines();

  runApp(
    SessionHost(
      restarter: appSessionRestarter,
      overrides: [envConfigProvider.overrideWithValue(envConfig), ...customerChatOverrides()],
    ),
  );
}
