import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/vendor_booking_provider.dart';
import 'booking_details_screen.dart';

class BookingPageScreen extends ConsumerWidget {
  const BookingPageScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = vendorBookingProvider(bookingId);
    final found = ref.watch(provider);
    if (found.valueOrNull case final entry?) return BookingDetailsScreen(entry: entry);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: AppLocalizations.of(context).bookingTitle),
      body: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: found.hasError
            ? ApiErrorRetry(error: found.error!, onRetry: () => ref.invalidate(provider))
            : const ShimmerCard(),
      ),
    );
  }
}
