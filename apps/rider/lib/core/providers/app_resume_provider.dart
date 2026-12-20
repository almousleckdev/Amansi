import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appResumeProvider = Provider<Stream<void>>((ref) {
  final controller = StreamController<void>.broadcast();
  final listener = AppLifecycleListener(onResume: () => controller.add(null));
  ref.onDispose(() {
    listener.dispose();
    unawaited(controller.close());
  });
  return controller.stream;
});
