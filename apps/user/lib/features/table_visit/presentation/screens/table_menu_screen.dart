import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/widgets/menu_sections.dart';
import '../../../restaurant/presentation/widgets/restaurant_menu_sliver.dart';
import '../../data/table_dto.dart';
import '../people_words.dart';
import '../providers/table_menu_provider.dart';

class TableMenuScreen extends ConsumerStatefulWidget {
  const TableMenuScreen({super.key, required this.table, required this.people});

  final TableDto table;
  final int people;

  @override
  ConsumerState<TableMenuScreen> createState() => _TableMenuScreenState();
}

class _TableMenuScreenState extends ConsumerState<TableMenuScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final table = widget.table;
    final provider = tableMenuProvider(table.location.id);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: table.location.businessDisplayName),
      bottomNavigationBar: AmansiBottomBar(
        child: Text(
          l10n.tableOrderWithWaiter,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      body: ref
          .watch(provider)
          .when(
            loading: () => const ShimmerListView(),
            error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(provider)),
            data: (menu) => CustomScrollView(
              controller: _scroll,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AmansiSpacing.m),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AmansiTag(
                        label: '${l10n.tableNumber(table.number)}, ${peopleWords(l10n, widget.people)}',
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                RestaurantMenuSliver(
                  sections: [for (final section in menuSections(menu, l10n)) section.atFullPrice()],
                  scrollController: _scroll,
                  pinnedHeight: 0,
                  onProductTap: null,
                  readOnly: true,
                ),
              ],
            ),
          ),
    );
  }
}
