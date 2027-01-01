import 'dart:async';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/booking_view.dart';
import '../providers/booking_list_providers.dart';
import '../widgets/booking_list_view.dart';

class BookingListScreen extends ConsumerStatefulWidget {
  const BookingListScreen({super.key, required this.view});

  final BookingView view;

  @override
  ConsumerState<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends ConsumerState<BookingListScreen> with PeriodicRefresh {
  @override
  void refreshFromServer() {
    if (!ref.read(appInForegroundProvider)()) return;
    unawaited(ref.read(bookingListProviders[widget.view]!.notifier).refreshUnlessScrolled());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(
        title: switch (widget.view) {
          BookingView.requests => l10n.bookingRequestsTitle,
          BookingView.history => l10n.historyTitle,
        },
      ),
      body: BookingListView(
        view: widget.view,
        canAnswer: ref.watch(
          vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.bookingUpdate) ?? false),
        ),
      ),
    );
  }
}
