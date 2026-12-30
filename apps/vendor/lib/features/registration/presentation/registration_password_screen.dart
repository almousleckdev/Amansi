import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_action_runner.dart';
import '../../../core/providers/app_links_provider.dart';
import '../../../core/providers/network_providers.dart';
import '../../../core/session/session_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/restaurant_application.dart';
import 'registration_providers.dart';

class RegistrationPasswordScreen extends ConsumerStatefulWidget {
  const RegistrationPasswordScreen({super.key, required this.application, required this.onboardingToken});

  final RestaurantApplication application;
  final String onboardingToken;

  @override
  ConsumerState<RegistrationPasswordScreen> createState() => _RegistrationPasswordScreenState();
}

class _RegistrationPasswordScreenState extends ConsumerState<RegistrationPasswordScreen> with ApiActionRunner {
  final _consent = SignInConsentController();

  @override
  void dispose() {
    _consent.dispose();
    super.dispose();
  }

  Future<void> _submit(String password) async {
    if (!_consent.require()) return;
    final navigator = Navigator.of(context);
    await run(() async {
      final repository = ref.read(registrationRepositoryProvider);
      final registered = ref.read(registeredSessionProvider(widget.onboardingToken).notifier);
      final session = ref.read(sessionProvider.notifier);
      final tokens = registered.state ??= await repository.register(
        widget.application,
        password: password,
        onboardingToken: widget.onboardingToken,
      );
      await repository.saveAddress(widget.application.location, accessToken: tokens.accessToken);
      await session.signIn(tokens);
      if (navigator.mounted) navigator.popUntil((route) => route.isFirst);
    }, invalidCredentialsMessage: AppLocalizations.of(context).registrationExpiredMessage);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final registered = ref.watch(registeredSessionProvider(widget.onboardingToken)) != null;
    return NewPasswordLayout(
      title: l10n.registrationPasswordTitle,
      description: registered && !busy ? l10n.addressNotSavedMessage : l10n.registrationPasswordMessage,
      saveLabel: registered ? l10n.retryAddressAction : l10n.sendApplicationAction,
      saving: busy,
      onSave: (_, password) => _submit(password),
      agreements: [
        LegalConsentRow(consent: _consent, onOpenPage: (path) => ref.read(appLinksProvider).openPage(context, path)),
      ],
    );
  }
}
