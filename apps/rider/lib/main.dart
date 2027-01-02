import 'package:amansi_crash/amansi_crash.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'core/calls/rider_background_messages.dart';
import 'core/calls/rider_call_overrides.dart';
import 'core/chat/rider_chat_overrides.dart';
import 'package:amansi_env_config/amansi_env_config.dart';
import 'core/providers/env_config_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(receiveRiderMessageInBackground);

  final crashReporter = CrashlyticsReporter();
  await crashReporter.configure(enabled: kReleaseMode);
  CrashReporting.install(crashReporter);

  final envConfig = EnvConfig.fromDartDefines();

  runApp(
    ProviderScope(
      overrides: [envConfigProvider.overrideWithValue(envConfig), ...riderChatOverrides(), ...riderCallOverrides()],
      child: const RiderApp(),
    ),
  );
}
