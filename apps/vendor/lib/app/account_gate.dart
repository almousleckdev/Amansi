import 'dart:async';

import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/push/push_preference.dart';
import '../core/push/push_registration_provider.dart';
import '../core/push/vendor_push_reactions.dart';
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
    _lifecycle = AppLifecycleListener(onResume: _refreshQuietly);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refreshQuietly() {
    if (!ref.read(vendorAccountProvider).hasValue) return;
    unawaited(ref.read(vendorAccountProvider.notifier).refreshQuietly());
  }

  bool _canWork(VendorAccount account) => account.status == BusinessStatus.active && !account.mustChangePassword;

  Widget _screenFor(VendorAccount account) {
    if (account.mustChangePassword) return const FirstPasswordScreen();
    if (_canWork(account)) return const VendorShell();
    return BusinessStatusScreen(account: account);
  }

  Widget _withAlerts(VendorAccount account) {
    final reactions = VendorPushReactions(context: context, ref: ref);
    return PushListener(
      enabled: !account.mustChangePassword && (ref.watch(pushPreferenceProvider).valueOrNull ?? false),
      registration: ref.watch(pushRegistrationProvider),
      presenter: ref.watch(alertPresenterProvider),
      shouldDisplay: reactions.shouldDisplay,
      onArrival: reactions.onArrival,
      onTap: reactions.onTap,
      child: _screenFor(account),
    );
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
          data: _withAlerts,
        );
  }
}
