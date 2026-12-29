import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_action_runner.dart';
import '../../../core/providers/network_providers.dart';
import '../../../core/support/open_support.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'code_sign_in_screen.dart';
import 'new_partner_note.dart';
import 'password_sign_in_screen.dart';
import 'restaurant_brand.dart';

class PhoneSignInScreen extends ConsumerStatefulWidget {
  const PhoneSignInScreen({super.key});

  @override
  ConsumerState<PhoneSignInScreen> createState() => _PhoneSignInScreenState();
}

class _PhoneSignInScreenState extends ConsumerState<PhoneSignInScreen> with ApiActionRunner {
  Future<void> _sendCode(String phoneNumber) async {
    final sent = await run(() => ref.read(vendorAuthRepositoryProvider).requestCode(phoneNumber));
    if (sent && mounted) _open(CodeSignInScreen(phoneNumber: phoneNumber));
  }

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PhoneSignInLayout(
      header: const RestaurantBrand(),
      title: l10n.signInTitle,
      description: l10n.signInDescription,
      footer: const NewPartnerNote(),
      busy: busy,
      sending: busy,
      onSendCode: _sendCode,
      onUsePassword: () => _open(const PasswordSignInScreen()),
      onHelp: () => openSupport(context, ref),
    );
  }
}
