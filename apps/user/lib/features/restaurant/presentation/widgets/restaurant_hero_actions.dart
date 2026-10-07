import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class RestaurantHeroActions extends StatelessWidget {
  const RestaurantHeroActions({super.key, required this.onFavorite, required this.onChat, required this.onShare});

  final VoidCallback onFavorite;
  final VoidCallback onChat;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AmansiCircleButton(icon: AmansiIcons.favorite, tooltip: l10n.favoriteAction, onPressed: onFavorite),
        const SizedBox(width: AmansiSpacing.s),
        AmansiCircleButton(icon: AmansiIcons.chat, tooltip: l10n.chatAction, onPressed: onChat),
        const SizedBox(width: AmansiSpacing.s),
        AmansiCircleButton(icon: AmansiIcons.share, tooltip: l10n.shareAction, onPressed: onShare),
      ],
    );
  }
}
