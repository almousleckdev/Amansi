import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../providers/booking_setup_provider.dart';
import '../widgets/booking_setup_form.dart';

class BookingSetupScreen extends ConsumerWidget {
  const BookingSetupScreen({super.key, required this.location});

  final RestaurantLocation location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = bookingSetupProvider(location.id);
    Widget page(Widget body) => Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: AppLocalizations.of(context).tablesAndRulesTitle),
      body: body,
    );
    return ref
        .watch(provider)
        .when(
          loading: () => page(const ShimmerListView()),
          error: (error, _) => page(ApiErrorRetry(error: error, onRetry: () => ref.invalidate(provider))),
          data: (setup) => BookingSetupForm(locationId: location.id, setup: setup),
        );
  }
}
