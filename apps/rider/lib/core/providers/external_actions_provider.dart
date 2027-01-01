import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final externalActionsProvider = Provider<ExternalActions>((ref) => DeviceExternalActions(defaultTargetPlatform));
