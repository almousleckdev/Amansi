import 'package:flutter/widgets.dart';

import '../adaptive/amansi_tappable.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_coupon_amount.dart';
import 'amansi_tag.dart';

class AmansiCouponCard extends StatelessWidget {
  const AmansiCouponCard({
    super.key,
    required this.value,
    required this.title,
    required this.footer,
    this.unit,
    this.detail,
    this.tag,
    this.muted = false,
    this.selected = false,
    this.onTap,
  });

  final String value;
  final String? unit;
  final String title;
  final String? detail;
  final String footer;
  final String? tag;
  final bool muted;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(16)),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: selected ? AmansiColors.primary : AmansiColors.shimmerBase, width: selected ? 2 : 1),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 104,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: AmansiSpacing.m),
              color: muted ? AmansiColors.shimmerBase : AmansiColors.primary,
              child: AmansiCouponAmount(
                value: value,
                unit: unit,
                color: muted ? AmansiColors.textMuted : AmansiColors.accent,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AmansiSpacing.m - 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    if (detail case final detail?)
                      Text(detail, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: AmansiSpacing.s,
                      runSpacing: AmansiSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          footer,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: muted ? AmansiColors.textMuted : AmansiColors.primarySoft,
                          ),
                        ),
                        if (tag case final tag?) AmansiTag(label: tag),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Semantics(
      selected: selected,
      child: onTap == null ? card : AmansiTappable(onTap: onTap, child: card),
    );
  }
}
