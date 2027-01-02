import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/save_picture.dart';
import '../../../../core/platform/share_picture.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../data/table_visit.dart';
import '../widgets/table_receipt.dart';
import '../widgets/visit_again_actions.dart';

class TableReceiptScreen extends ConsumerStatefulWidget {
  const TableReceiptScreen({super.key, required this.visit});

  final TableVisit visit;

  @override
  ConsumerState<TableReceiptScreen> createState() => _TableReceiptScreenState();
}

class _TableReceiptScreenState extends ConsumerState<TableReceiptScreen> {
  final _receipt = GlobalKey();

  String _fileName(AppLocalizations l10n) => '${l10n.receiptTitle} ${widget.visit.ordersIPaid.first.reference}';

  Future<void> _share() {
    final l10n = AppLocalizations.of(context);
    final visit = widget.visit;
    return sharePicture(
      ref,
      of: _receipt,
      fileName: _fileName(l10n),
      text: l10n.receiptShareText(visit.restaurant.businessName, visit.paidByMe.format(l10n.localeName)),
    );
  }

  Future<void> _save() {
    final l10n = AppLocalizations.of(context);
    return savePicture(
      context,
      ref,
      of: _receipt,
      fileName: _fileName(l10n),
      savedMessage: l10n.receiptSaved,
      failedMessage: l10n.receiptNotSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(
        title: l10n.receiptTitle,
        actions: [AmansiIconButton(icon: AmansiIcons.share, tooltip: l10n.shareAction, onPressed: _share)],
      ),
      bottomNavigationBar: BottomActionBar(actionLabel: l10n.receiptDownload, loading: false, onPressed: _save),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AmansiSpacing.m,
          children: [
            RepaintBoundary(
              key: _receipt,
              child: TableReceipt(
                visit: widget.visit,
                customerName: ref.watch(customerProfileProvider).valueOrNull?.name,
              ),
            ),
            VisitAgainActions(visit: widget.visit),
          ],
        ),
      ),
    );
  }
}
