import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class RestaurantHero extends StatelessWidget {
  const RestaurantHero({super.key, required this.card, this.coverImageUrl});

  static const _coverHeight = 190.0;
  static const _cardOverlap = 64.0;

  final Widget card;
  final String? coverImageUrl;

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
          child: const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AmansiSpacing.s),
              child: Align(
                alignment: Alignment.topLeft,
                child: AmansiBackButton(backgroundColor: Colors.black45, iconColor: AmansiColors.surface),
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
