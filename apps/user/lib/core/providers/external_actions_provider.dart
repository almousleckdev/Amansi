import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../platform/sharing_actions.dart';
import '../platform/device_sharing_actions.dart';

final externalActionsProvider = Provider<SharingActions>((ref) => DeviceSharingActions(defaultTargetPlatform));
