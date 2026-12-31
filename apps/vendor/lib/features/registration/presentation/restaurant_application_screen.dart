import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'registration_draft.dart';
import 'registration_password_screen.dart';
import 'registration_providers.dart';
import '../../restaurant/presentation/widgets/address_section.dart';
import 'widgets/business_section.dart';
import 'widgets/delete_unregistered_account_button.dart';
import 'widgets/documents_section.dart';
import 'widgets/owner_section.dart';

class RestaurantApplicationScreen extends ConsumerStatefulWidget {
  const RestaurantApplicationScreen({super.key, required this.phoneNumber, required this.onboardingToken});

  final String phoneNumber;
  final String onboardingToken;

  @override
  ConsumerState<RestaurantApplicationScreen> createState() => _RestaurantApplicationScreenState();
}

class _RestaurantApplicationScreenState extends ConsumerState<RestaurantApplicationScreen> {
  late final _draft = RegistrationDraft(phoneNumber: widget.phoneNumber);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _continue() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          RegistrationPasswordScreen(application: _draft.toApplication(), onboardingToken: widget.onboardingToken),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final registered = ref.watch(registeredSessionProvider(widget.onboardingToken)) != null;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.registerAction),
      body: ListenableBuilder(
        listenable: _draft,
        builder: (context, _) => ApplicationFormLayout(
          submitLabel: l10n.continueAction,
          complete: _draft.isComplete,
          onIncomplete: _draft.showProblems,
          onSubmit: _continue,
          footer: registered ? null : DeleteUnregisteredAccountButton(onboardingToken: widget.onboardingToken),
          children: [
            BusinessSection(draft: _draft),
            AddressSection(draft: _draft.address, openingWeek: _draft.openingWeek, problemsShown: _draft.problemsShown),
            OwnerSection(draft: _draft),
            DocumentsSection(draft: _draft),
          ],
        ),
      ),
    );
  }
}
