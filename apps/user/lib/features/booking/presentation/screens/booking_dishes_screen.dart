import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/application/dish_selection.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../../../restaurant/presentation/widgets/dish_chooser.dart';

class BookingDishesScreen extends StatefulWidget {
  const BookingDishesScreen({super.key, required this.menu, required this.selection});

  final RestaurantMenuDto menu;
  final DishSelection selection;

  @override
  State<BookingDishesScreen> createState() => _BookingDishesScreenState();
}

class _BookingDishesScreenState extends State<BookingDishesScreen> {
  late final DishSelection _selection = widget.selection.copy();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = _selection.total?.format(l10n.localeName);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.bookingChooseDishesTitle),
      body: DishChooser(
        menu: widget.menu,
        selection: _selection,
        onAdd: (dish) => setState(() => _selection.add(dish)),
        onTakeOne: (productId) => setState(() => _selection.takeOne(productId)),
      ),
      bottomNavigationBar: BottomActionBar(
        loading: false,
        summary: total == null ? null : '${BookingStrings.of(context).dishes(_selection.count)}, $total',
        actionLabel: l10n.bookingAddDishesAction,
        onPressed: _selection.isEmpty && widget.selection.isEmpty ? null : () => Navigator.of(context).pop(_selection),
      ),
    );
  }
}
