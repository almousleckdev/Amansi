import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../data/booking_setup.dart';
import '../providers/booking_setup_provider.dart';

class BookingSetupLoader extends ConsumerWidget {
  const BookingSetupLoader({
    super.key,
    required this.title,
    required this.locationId,
    required this.builder,
    this.saving = false,
    this.actions = const [],
    this.bottomBar,
  });

  final String title;
  final String locationId;
  final List<Widget> Function(BookingSetup setup) builder;
  final bool saving;
  final List<Widget> actions;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = bookingSetupProvider(locationId);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: title, actions: actions),
      bottomNavigationBar: bottomBar,
      body: ref
          .watch(provider)
          .when(
            loading: () => const ShimmerListView(),
            error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(provider)),
            data: (setup) => AbsorbPointer(
              absorbing: saving,
              child: ListView(padding: const EdgeInsets.all(AmansiSpacing.m), children: builder(setup)),
            ),
          ),
    );
  }
}
