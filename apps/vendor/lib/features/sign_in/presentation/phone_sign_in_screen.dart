import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_action_runner.dart';
import '../../../core/providers/app_links_provider.dart';
import '../../../core/providers/network_providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'code_sign_in_screen.dart';
import 'new_partner_note.dart';
import 'password_sign_in_screen.dart';
import 'restaurant_brand.dart';

class PhoneSignInScreen extends ConsumerStatefulWidget {
  const PhoneSignInScreen({super.key, this.registering = false});

  final bool registering;

  @override
  ConsumerState<PhoneSignInScreen> createState() => _PhoneSignInScreenState();
}

class _PhoneSignInScreenState extends ConsumerState<PhoneSignInScreen> with ApiActionRunner {
  Future<void> _sendCode(String phoneNumber) async {
    final sent = await run(() => ref.read(vendorAuthRepositoryProvider).requestCode(phoneNumber));
    if (sent && mounted) _open(CodeSignInScreen(phoneNumber: phoneNumber, registering: widget.registering));
  }

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final registering = widget.registering;
    return PhoneSignInLayout(
      header: registering ? null : const RestaurantBrand(),
      title: registering ? l10n.registerAction : l10n.signInTitle,
      description: registering ? l10n.registrationPhoneMessage : l10n.signInDescription,
      footer: registering ? null : const NewPartnerNote(),
      busy: busy,
      sending: busy,
      onSendCode: _sendCode,
      onUsePassword: registering ? null : () => _open(const PasswordSignInScreen()),
      onHelp: () => ref.read(appLinksProvider).openHelp(context),
    );
  }
}
