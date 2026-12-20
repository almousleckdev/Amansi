import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:rider_app/features/settings/presentation/providers/locale_controller.dart';

class PendingLocaleController extends LocaleController {
  @override
  Future<Locale> build() => Completer<Locale>().future;
}
