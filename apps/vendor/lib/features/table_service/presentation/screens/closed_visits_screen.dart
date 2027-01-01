import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/filter_chip_bar.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/closed_visits_providers.dart';
import '../widgets/closed_visit_row.dart';

class ClosedVisitsScreen extends ConsumerStatefulWidget {
  const ClosedVisitsScreen({super.key});

  @override
  ConsumerState<ClosedVisitsScreen> createState() => _ClosedVisitsScreenState();
}

class _ClosedVisitsScreenState extends ConsumerState<ClosedVisitsScreen> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = closedVisitsProviders.values.elementAt(_selected);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.closedVisitsTitle),
      body: Column(
        children: [
          FilterChipBar(
            labels: [l10n.allVisitsFilter, l10n.leftUnpaidLabel],
            selectedIndex: _selected,
            onSelected: (index) => setState(() => _selected = index),
          ),
          Expanded(
            child: PagedListView(
              key: ValueKey(_selected),
              list: ref.watch(provider),
              onRetry: () => ref.invalidate(provider),
              onRefresh: ref.read(provider.notifier).refreshQuietly,
              onLoadMore: () => unawaited(ref.read(provider.notifier).loadMore()),
              empty: AmansiEmptyState(
                icon: AmansiIcons.table,
                title: l10n.noClosedVisitsTitle,
                message: l10n.noClosedVisitsMessage,
              ),
              builder: (visits) => [
                AmansiSectionCard(
                  child: Column(
                    children: [
                      for (final (index, visit) in visits.indexed) ...[
                        if (index > 0) const AmansiDivider(),
                        ClosedVisitRow(key: ValueKey(visit.id), visit: visit),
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
