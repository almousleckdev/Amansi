import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class RestaurantHero extends StatelessWidget {
  const RestaurantHero({super.key, required this.card, this.coverImageUrl, this.actions});

  static const _coverHeight = 190.0;
  static const _cardOverlap = 64.0;

  final Widget card;
  final String? coverImageUrl;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final bandHeight = MediaQuery.paddingOf(context).top + _coverHeight;
    return Stack(
      children: [
        SizedBox(
          height: bandHeight,
          width: double.infinity,
          child: _Cover(url: coverImageUrl),
        ),
        SizedBox(
          height: bandHeight,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AmansiSpacing.s),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AmansiBackButton(backgroundColor: Colors.black45, iconColor: AmansiColors.surface),
                  ?actions,
                ],
              ),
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

class _Cover extends StatelessWidget {
  const _Cover({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(color: AmansiColors.primary);
    if (url == null) return fallback;
    return Image.network(url!, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
  }
}
