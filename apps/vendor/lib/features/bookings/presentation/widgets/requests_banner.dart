import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/booking_view.dart';
import '../providers/waiting_bookings_provider.dart';
import '../screens/booking_list_screen.dart';

class RequestsBanner extends ConsumerWidget {
  const RequestsBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final waiting = ref.watch(waitingBookingsProvider).valueOrNull ?? 0;
    if (waiting == 0) return const SizedBox.shrink();
    final canAnswer = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.bookingUpdate) ?? false),
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, 0),
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.requestsToAnswer(waiting),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.surface),
                ),
                Text(l10n.requestsCloseNote, style: const TextStyle(fontSize: 13, color: AmansiColors.surface)),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.m),
          ActionButton(
            label: canAnswer ? l10n.answerRequestsAction : l10n.seeRequestsAction,
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const BookingListScreen(view: BookingView.requests))),
          ),
        ],
      ),
    );
  }
}
