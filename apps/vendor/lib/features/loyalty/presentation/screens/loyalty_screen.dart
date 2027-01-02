import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../menu/presentation/providers/menu_provider.dart';
import '../providers/loyalty_provider.dart';
import '../widgets/loyalty_form.dart';

class LoyaltyScreen extends ConsumerWidget {
  const LoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(loyaltyProvider);
    final menu = ref.watch(menuProvider);
    final error = overview.error ?? menu.error;
    if ((overview.valueOrNull, menu.valueOrNull) case (final overview?, final menu?)) {
      return LoyaltyForm(overview: overview, dishes: menu.dishes);
    }
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: AppLocalizations.of(context).loyaltyTitle),
      body: error == null
          ? const ShimmerListView()
          : ApiErrorRetry(
              error: error,
              onRetry: () {
                ref.invalidate(loyaltyProvider);
                ref.invalidate(menuProvider);
              },
            ),
    );
  }
}
