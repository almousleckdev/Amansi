import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/business_profile_provider.dart';
import '../widgets/profile_form.dart';

class BusinessProfileScreen extends ConsumerWidget {
  const BusinessProfileScreen({super.key});

  Widget _around(BuildContext context, Widget body) => Scaffold(
    backgroundColor: AmansiColors.surfaceMuted,
    appBar: AmansiAppBar(title: AppLocalizations.of(context).profileTitle),
    body: body,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(businessProfileProvider)
      .when(
        loading: () => _around(context, const ShimmerListView()),
        error: (error, _) =>
            _around(context, ApiErrorRetry(error: error, onRetry: () => ref.invalidate(businessProfileProvider))),
        data: (profile) => ProfileForm(profile: profile),
      );
}
