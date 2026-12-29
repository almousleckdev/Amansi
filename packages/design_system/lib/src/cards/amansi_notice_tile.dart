import 'package:flutter/widgets.dart';

import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_notice_symbol.dart';

class AmansiNoticeTile extends StatelessWidget {
  const AmansiNoticeTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
    required this.onTap,
  });

  static const unreadKey = Key('amansi_notice_unread');
  static const _symbolSize = 46.0;
  static const _dotSize = 10.0;

  final AmansiIconData icon;
  final Color color;
  final String title;
  final String body;
  final String time;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: unread ? AmansiColors.primary.withValues(alpha: 0.06) : AmansiColors.surface,
      child: AmansiTappable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s + 2),
          child: Row(
            children: [
              AmansiNoticeSymbol(icon: icon, color: color, size: _symbolSize),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                        color: AmansiColors.textPrimary,
                      ),
                    ),
                    if (body.isNotEmpty)
                      Text(body, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
                    Text(time, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
                  ],
                ),
              ),
              if (unread) ...[
                const SizedBox(width: AmansiSpacing.s),
                Container(
                  key: unreadKey,
                  width: _dotSize,
                  height: _dotSize,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: AmansiColors.danger),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
