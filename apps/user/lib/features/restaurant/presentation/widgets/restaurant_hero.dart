import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class RestaurantHero extends StatelessWidget {
  const RestaurantHero({super.key, required this.card});

  static const _backButtonRowHeight = 56.0;
  static const _cardOverlap = 48.0;

  final Widget card;

  @override
  Widget build(BuildContext context) {
    final bandHeight = MediaQuery.paddingOf(context).top + _backButtonRowHeight + _cardOverlap;
    return Stack(
      children: [
        Container(
          height: bandHeight,
          width: double.infinity,
          color: AmansiColors.primary,
          alignment: Alignment.topLeft,
          child: const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AmansiSpacing.s),
              child: AmansiBackButton(backgroundColor: AmansiColors.surface),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            top: bandHeight - _cardOverlap,
            left: AmansiSpacing.m,
            right: AmansiSpacing.m,
          ),
          child: card,
        ),
      ],
    );
  }
}
