import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/device_external_actions.dart';
import '../platform/external_actions.dart';

final externalActionsProvider = Provider<ExternalActions>((ref) => DeviceExternalActions(defaultTargetPlatform));
