import 'package:flutter/widgets.dart';

typedef CodeScannerBuilder =
    Widget Function({
      required ValueChanged<String> onCode,
      required Widget Function(String message) onUnavailable,
      required bool hasRead,
    });
