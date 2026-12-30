import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/chat/vendor_chat_overrides.dart';
import 'core/providers/env_config_provider.dart';
import 'core/providers/network_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(ringInBackground);
  runApp(
    ProviderScope(
      overrides: [
        ...vendorChatOverrides(),
        liveTrackingOverride(
          actor: ApiActor.vendor,
          client: (ref) => ref.watch(apiClientProvider),
          serverUrl: (ref) => ref.watch(envConfigProvider).apiBaseUrl,
        ),
      ],
      child: const VendorApp(),
    ),
  );
}
