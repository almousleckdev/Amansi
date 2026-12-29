import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/core/providers/network_providers.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_auth_repository.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_profile_dto.dart';
import 'package:rider_app/features/rider_onboarding/presentation/widgets/rider_application_form.dart';
import 'package:rider_app/l10n/generated/app_localizations.dart';

import 'fixed_document_picker.dart';

class ApplicationFormHost extends StatelessWidget {
  const ApplicationFormHost({
    super.key,
    required this.repository,
    required this.profile,
    this.correcting = true,
    this.platform = TargetPlatform.android,
  });

  final DriverAuthRepository repository;
  final DriverProfileDto profile;
  final bool correcting;
  final TargetPlatform platform;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [driverAuthRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(platform: platform),
        locale: const Locale('en'),
        home: Scaffold(
          body: RiderApplicationForm(
            token: 'status-token',
            profile: profile,
            correcting: correcting,
            picker: const FixedDocumentPicker(),
          ),
        ),
      ),
    );
  }
}
