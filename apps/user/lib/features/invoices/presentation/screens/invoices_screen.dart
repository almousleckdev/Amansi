import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../table_visit/data/table_visit.dart';
import '../../../table_visit/presentation/providers/table_receipts_provider.dart';
import '../providers/invoice_orders_provider.dart';
import '../widgets/invoice_tile.dart';
import '../widgets/table_receipt_tile.dart';
import 'invoice_screen.dart';

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.invoicesTitle),
      body: ref
          .watch(invoiceOrdersProvider)
          .whenKeepingData(
            loading: () => const ShimmerListView(),
            error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(invoiceSourceProvider)),
            data: (orders) {
              final visits = ref.watch(tableReceiptsProvider).valueOrNull ?? const <TableVisit>[];
              if (orders.isEmpty && visits.isEmpty) {
                return Center(
                  child: AmansiEmptyState(
                    icon: AmansiIcons.orders,
                    title: l10n.invoicesEmpty,
                    message: l10n.invoicesEmptyMessage,
                  ),
                );
              }
              return AmansiRefreshableList(
                onRefresh: () => refreshOrExplain(context, () async {
                  ref.invalidate(invoiceSourceProvider);
                  ref.invalidate(invoiceOrdersProvider);
                  ref.invalidate(tableReceiptsProvider);
                  await ref.read(invoiceOrdersProvider.future);
                }),
                padding: const EdgeInsets.all(AmansiSpacing.m),
                children: [
                  for (final visit in visits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                      child: TableReceiptTile(visit: visit),
                    ),
                  for (final order in orders)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                      child: InvoiceTile(
                        order: order,
                        onOpen: () => Navigator.of(
                          context,
                        ).push(MaterialPageRoute<void>(builder: (_) => InvoiceScreen(order: order))),
                      ),
                    ),
                ],
              );
            },
          ),
    );
  }
}
