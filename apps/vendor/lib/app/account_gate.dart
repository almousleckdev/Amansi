import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/account/data/business_status.dart';
import '../features/account/data/vendor_account.dart';
import '../features/account/presentation/business_status_screen.dart';
import '../features/account/presentation/first_password_screen.dart';
import '../features/account/presentation/vendor_account_provider.dart';
import 'account_error_screen.dart';
import 'loading_screen.dart';
import 'return_to_first_screen.dart';
import 'vendor_shell.dart';

class AccountGate extends ConsumerStatefulWidget {
  const AccountGate({super.key});

  @override
  ConsumerState<AccountGate> createState() => _AccountGateState();
}

class _AccountGateState extends ConsumerState<AccountGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_refreshQuietly()));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refreshQuietly() async {
    if (!ref.read(vendorAccountProvider).hasValue) return;
    try {
      await ref.read(vendorAccountProvider.notifier).refresh();
    } on ApiException {
      return;
    }
  }

  bool _canWork(VendorAccount account) => account.status == BusinessStatus.active && !account.mustChangePassword;

  Widget _screenFor(VendorAccount account) {
    if (account.mustChangePassword) return const FirstPasswordScreen();
    if (_canWork(account)) return const VendorShell();
    return BusinessStatusScreen(account: account);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(vendorAccountProvider, (_, account) {
      final known = account.valueOrNull;
      if (known != null && !_canWork(known)) returnToFirstScreen(context);
    });
    return ref
        .watch(vendorAccountProvider)
        .when(
          loading: () => const LoadingScreen(),
          error: (error, _) => AccountErrorScreen(error: error, onRetry: () => ref.invalidate(vendorAccountProvider)),
          data: _screenFor,
        );
  }
}
