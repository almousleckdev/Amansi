import 'package:amansi_crash/amansi_crash.dart';
import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/session_host.dart';
import 'core/calls/customer_background_messages.dart';
import 'core/calls/customer_call_overrides.dart';
import 'core/chat/customer_chat_overrides.dart';
import 'core/config/customer_env_config.dart';
import 'core/providers/env_config_provider.dart';
import 'core/providers/network_providers.dart';
import 'core/session/session_restarter_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(receiveCustomerMessageInBackground);

  final crashReporter = CrashlyticsReporter();
  await crashReporter.configure(enabled: kReleaseMode);
  CrashReporting.install(crashReporter);

  final envConfig = CustomerEnvConfig.fromDartDefines();

  runApp(
    SessionHost(
      restarter: appSessionRestarter,
      overrides: [
        envConfigProvider.overrideWithValue(envConfig),
        ...customerChatOverrides(),
        ...customerCallOverrides(),
        liveTrackingOverride(
          actor: ApiActor.customer,
          client: (ref) => ref.watch(apiClientProvider),
          serverUrl: (ref) => ref.watch(envConfigProvider).apiBaseUrl,
        ),
      ],
    ),
  );
}
