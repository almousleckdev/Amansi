import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/application_correction_provider.dart';
import '../widgets/application_correction_form.dart';

class ResubmitApplicationScreen extends ConsumerWidget {
  const ResubmitApplicationScreen({super.key, required this.token});

  final String token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AmansiAppBar(title: l10n.resubmitScreenTitle, backgroundColor: Colors.white),
      body: SafeArea(
        child: ref
            .watch(applicationProfileProvider(token))
            .when(
              loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
              error: (error, _) => ErrorRetryView(
                error: error,
                onRetry: () => ref.invalidate(applicationProfileProvider(token)),
              ),
              data: (profile) => ApplicationCorrectionForm(token: token, profile: profile),
            ),
      ),
    );
  }
}
