import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'floating_circle_button.dart';

class ItemSheetActions extends StatelessWidget {
  const ItemSheetActions({super.key, required this.onChat, required this.onShare});

  final VoidCallback onChat;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingCircleButton(icon: AmansiIcons.chat, tooltip: l10n.chatAction, onPressed: onChat),
        const SizedBox(width: AmansiSpacing.s),
        FloatingCircleButton(icon: AmansiIcons.share, tooltip: l10n.shareAction, onPressed: onShare),
      ],
    );
  }
}
