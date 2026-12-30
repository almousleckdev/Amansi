import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

extension RefreshEvery on Ref {
  void refreshEvery(Duration interval) {
    final timer = Timer(interval, invalidateSelf);
    onDispose(timer.cancel);
  }
}
