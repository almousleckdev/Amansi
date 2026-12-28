import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../screens/phone_entry_mode.dart';
import '../screens/phone_entry_screen.dart';
import '../screens/set_password_screen.dart';
import 'auth_entry_route.dart';
import 'complete_sign_in.dart';

void followAuthState(BuildContext context, WidgetRef ref, AuthState state, {String? invalidCredentialsMessage}) {
  if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
  final notifier = ref.read(authNotifierProvider.notifier);
  if (state.error case final error?) {
    notifier.clearError();
    showAmansiMessage(
      context,
      localizeApiError(context, error, invalidCredentialsMessage: invalidCredentialsMessage),
      tone: AmansiMessageTone.error,
    );
    return;
  }
  switch (state.successEvent) {
    case 'signedIn' || 'verifyOtpAndLogin' || 'loginWithPassword' || 'setFirstPassword':
      notifier.clearSuccess();
      completeSignIn(context, ref);
    case 'phoneRequired':
      notifier.clearSuccess();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              PhoneEntryScreen(mode: PhoneEntryMode.linkAfterOAuth, verificationToken: state.verificationToken),
        ),
      );
    case 'passwordRequired':
      notifier.clearSuccess();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => SetPasswordScreen(pendingSession: state.pendingSession)),
        (route) => route.isFirst || route.settings.name == authEntryRouteName,
      );
  }
}
