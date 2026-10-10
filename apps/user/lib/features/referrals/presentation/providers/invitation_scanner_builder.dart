import 'package:flutter/widgets.dart';

typedef InvitationScannerBuilder =
    Widget Function(BuildContext context, ValueChanged<String> onCode, Widget Function(String message) onUnavailable);
