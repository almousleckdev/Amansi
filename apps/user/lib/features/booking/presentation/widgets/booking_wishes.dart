import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/application/dish_selection.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../../../restaurant/presentation/widgets/chosen_dishes_section.dart';
import '../../application/booking_draft.dart';
import '../screens/booking_dishes_screen.dart';
import 'booking_note_card.dart';

class BookingWishes extends StatelessWidget {
  const BookingWishes({super.key, required this.menu, required this.draft, required this.onChanged});

  final RestaurantMenuDto menu;
  final BookingDraft draft;
  final VoidCallback onChanged;

  Future<void> _chooseDishes(BuildContext context) async {
    final chosen = await Navigator.of(context).push<DishSelection>(
      MaterialPageRoute<DishSelection>(
        builder: (_) => BookingDishesScreen(menu: menu, selection: draft.dishes),
      ),
    );
    if (chosen == null || !context.mounted) return;
    draft.dishes = chosen;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChosenDishesSection(
          title: l10n.bookingDishesTitle,
          subtitle: l10n.bookingDishesHint,
          dishes: draft.dishes,
          onAdd: () => _chooseDishes(context),
          onRemove: (index) {
            draft.dishes.removeAt(index);
            onChanged();
          },
        ),
        const SizedBox(height: AmansiSpacing.m),
        BookingNoteCard(
          note: draft.note,
          onChanged: (note) {
            draft.note = note;
            onChanged();
          },
        ),
      ],
    );
  }
}
