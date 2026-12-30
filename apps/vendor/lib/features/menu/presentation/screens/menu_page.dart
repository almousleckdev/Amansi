import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/vendor_tab.dart';
import '../../../../app/vendor_tab_provider.dart';
import '../../../../core/network/api_error_retry.dart';
import '../../../../core/widgets/page_title.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/dish.dart';
import '../../data/menu_filter.dart';
import '../../data/restaurant_menu.dart';
import '../providers/menu_provider.dart';
import '../widgets/menu_filter_bar.dart';
import '../widgets/menu_shelves.dart';
import 'dish_screen.dart';

class MenuPage extends ConsumerStatefulWidget {
  const MenuPage({super.key});

  @override
  ConsumerState<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends ConsumerState<MenuPage> with PeriodicRefresh {
  final _search = TextEditingController();
  MenuFilter _filter = MenuFilter.all;
  bool _searching = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  void refreshFromServer() {
    if (ref.read(vendorTabProvider) != VendorTab.menu || !ref.read(appInForegroundProvider)()) return;
    unawaited(_refresh());
  }

  Future<void> _refresh() => ref.read(menuProvider.notifier).refreshQuietly();

  void _toggleSearch() => setState(() {
    _searching = !_searching;
    _search.clear();
  });

  void _openDish(Dish? dish) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DishScreen(dish: dish)));

  Widget _menu(RestaurantMenu menu, {required bool canEdit}) {
    final l10n = AppLocalizations.of(context);
    if (menu.dishes.isEmpty) {
      return AmansiRefreshableList(
        onRefresh: _refresh,
        children: [
          AmansiEmptyState(
            icon: AmansiIcons.restaurant,
            title: l10n.menuEmptyTitle,
            message: canEdit ? l10n.menuEmptyMessage : l10n.menuEmptyStaffMessage,
          ),
        ],
      );
    }
    return Column(
      children: [
        if (_searching)
          Container(
            color: AmansiColors.surface,
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, 0),
            child: AmansiSearchBar(
              hintText: l10n.menuSearchHint,
              controller: _search,
              autofocus: true,
              onChanged: (_) => setState(() {}),
            ),
          ),
        MenuFilterBar(menu: menu, selected: _filter, onSelected: (filter) => setState(() => _filter = filter)),
        Expanded(
          child: MenuShelves(
            shelves: menu.shelves(filter: _filter, search: _search.text),
            onRefresh: _refresh,
            onDishTap: canEdit ? _openDish : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canEdit = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.menuUpdate) ?? false),
    );
    ref.listen(vendorTabProvider, (_, tab) => refreshFromServer());
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(
        centerTitle: false,
        titleWidget: PageTitle(l10n.menuTabLabel),
        actions: [
          AmansiIconButton(
            icon: _searching ? AmansiIcons.close : AmansiIcons.search,
            tooltip: l10n.menuSearchAction,
            onPressed: _toggleSearch,
          ),
          if (canEdit) ...[
            const SizedBox(width: AmansiSpacing.xs),
            AmansiButton(
              label: l10n.menuAddAction,
              compact: true,
              pill: true,
              backgroundColor: AmansiColors.accent,
              foregroundColor: AmansiColors.textPrimary,
              onPressed: () => _openDish(null),
            ),
            const SizedBox(width: AmansiSpacing.s),
          ],
        ],
      ),
      body: ref
          .watch(menuProvider)
          .when(
            loading: () => const ShimmerListView(),
            error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(menuProvider)),
            data: (menu) => _menu(menu, canEdit: canEdit),
          ),
    );
  }
}
