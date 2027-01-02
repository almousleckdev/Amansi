import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/page_tabs.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/restaurant_customer.dart';
import '../providers/customer_list_providers.dart';
import '../widgets/customer_row.dart';
import 'customer_details_screen.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  bool _regularsOnly = true;

  void _open(RestaurantCustomer customer) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CustomerDetailsScreen(customerId: customer.id, firstName: customer.firstName),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = customerListProviders[_regularsOnly]!;
    final list = ref.watch(provider);
    final total = list.valueOrNull?.total ?? 0;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.myCustomersTitle),
      body: Column(
        children: [
          PageTabs(
            labels: [l10n.regularsTab, l10n.everyoneTab],
            selectedIndex: _regularsOnly ? 0 : 1,
            onChanged: (index) => setState(() => _regularsOnly = index == 0),
          ),
          Expanded(
            child: PagedListView(
              key: ValueKey(_regularsOnly),
              list: list,
              onRetry: () => ref.invalidate(provider),
              onRefresh: ref.read(provider.notifier).refreshQuietly,
              onLoadMore: () => unawaited(ref.read(provider.notifier).loadMore()),
              empty: AmansiEmptyState(
                icon: AmansiIcons.guests,
                title: _regularsOnly ? l10n.noRegularsTitle : l10n.noCustomersTitle,
                message: _regularsOnly ? l10n.noRegularsMessage : l10n.noCustomersMessage,
              ),
              builder: (customers) => [
                AmansiSectionCard(
                  title: _regularsOnly ? l10n.regularsCount(total) : l10n.customersCount(total),
                  subtitle: _regularsOnly ? l10n.regularsRule : l10n.customersRule,
                  child: Column(
                    children: [
                      for (final (index, customer) in customers.indexed) ...[
                        if (index > 0) const AmansiDivider(),
                        CustomerRow(
                          key: ValueKey(customer.id),
                          customer: customer,
                          now: ref.watch(clockProvider)(),
                          onTap: () => _open(customer),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
