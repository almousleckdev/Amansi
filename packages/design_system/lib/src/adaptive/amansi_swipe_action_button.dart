import 'package:flutter/widgets.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_swipe_action.dart';
import 'amansi_tappable.dart';

class AmansiSwipeActionButton extends StatelessWidget {
  const AmansiSwipeActionButton({super.key, required this.action, required this.width, required this.onTap});

  final AmansiSwipeAction action;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ColoredBox(
        color: action.color,
        child: Semantics(
          button: true,
          label: action.label,
          excludeSemantics: true,
          child: AmansiTappable(
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AmansiIcon(action.icon, color: AmansiColors.surface, size: 20),
                const SizedBox(height: 4),
                Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AmansiColors.surface, fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
