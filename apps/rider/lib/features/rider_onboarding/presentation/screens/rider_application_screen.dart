import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/rider_application_provider.dart';
import '../widgets/rider_application_form.dart';

class RiderApplicationScreen extends ConsumerWidget {
  const RiderApplicationScreen({super.key, required this.token, this.phoneNumber, this.correcting = false});

  final String token;
  final String? phoneNumber;
  final bool correcting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return RiderPage(
      title: correcting ? l10n.resubmitScreenTitle : l10n.applicationTitle,
      showBack: Navigator.of(context).canPop(),
      bodyColor: AmansiColors.surfaceMuted,
      body: ref
          .watch(applicationProfileProvider(token))
          .when(
            loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
            error: (error, _) =>
                ErrorRetryView(error: error, onRetry: () => ref.invalidate(applicationProfileProvider(token))),
            data: (profile) =>
                RiderApplicationForm(token: token, profile: profile, phoneNumber: phoneNumber, correcting: correcting),
          ),
    );
  }
}
