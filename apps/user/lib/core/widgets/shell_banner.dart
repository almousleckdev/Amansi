import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ShellBanner extends StatelessWidget {
  const ShellBanner({
    super.key,
    required this.logoUrl,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  static const _maxWidth = 320.0;

  final String? logoUrl;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: _maxWidth),
    child: AmansiTappable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AmansiSpacing.s, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.s),
        decoration: BoxDecoration(
          color: AmansiColors.primary,
          borderRadius: BorderRadius.circular(32),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmansiAvatar(
              imageUrl: logoUrl,
              size: 38,
              backgroundColor: AmansiColors.surface,
              placeholder: AmansiIcons.restaurant,
            ),
            const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AmansiColors.surface),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: AmansiColors.surface.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AmansiSpacing.s),
            const AmansiIcon(AmansiIcons.chevronRight, size: 18, color: AmansiColors.surface),
          ],
        ),
      ),
    ),
  );
}
