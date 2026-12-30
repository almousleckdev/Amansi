import 'dart:async';

import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

class PendingLocaleController extends LanguageNotifier {
  PendingLocaleController() : super(storageKey: 'pending');

  @override
  Future<Locale> build() => Completer<Locale>().future;
}
