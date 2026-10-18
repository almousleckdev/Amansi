import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/live_connection_registry.dart';

final liveConnectionRegistryProvider = Provider<LiveConnectionRegistry>((ref) => LiveConnectionRegistry());
