import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/extra_offers_provider.dart';
import '../widgets/extra_offers_form.dart';

class ExtraOffersScreen extends ConsumerWidget {
  const ExtraOffersScreen({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = extraOffersProvider(locationId);
    final saved = ref.watch(provider);
    if (saved.valueOrNull case final extras?) return ExtraOffersForm(locationId: locationId, saved: extras);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: AppLocalizations.of(context).extrasTitle),
      body: saved.hasError
          ? ApiErrorRetry(error: saved.error!, onRetry: () => ref.invalidate(provider))
          : const ShimmerListView(),
    );
  }
}
