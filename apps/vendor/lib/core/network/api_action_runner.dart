import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'show_api_error.dart';

mixin ApiActionRunner<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _busy = false;

  bool get busy => _busy;

  Future<bool> run(
    Future<void> Function() action, {
    String? invalidCredentialsMessage,
    String? refusedMessage,
    String Function(BuildContext context, ApiException failure)? describe,
  }) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await action();
      return true;
    } on ApiException catch (failure) {
      if (mounted) {
        showApiError(
          context,
          failure,
          invalidCredentialsMessage: invalidCredentialsMessage,
          refusedMessage: refusedMessage,
          describe: describe,
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
