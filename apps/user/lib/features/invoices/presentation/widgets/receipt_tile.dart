import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

class ReceiptTile extends StatelessWidget {
  const ReceiptTile({
    super.key,
    required this.logoUrl,
    required this.name,
    required this.detail,
    required this.total,
    required this.onOpen,
    this.child,
  });

  final String? logoUrl;
  final String name;
  final String detail;
  final MoneyDto total;
  final VoidCallback onOpen;
  final Widget? child;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onOpen,
    child: Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Row(
        children: [
          AmansiAvatar(
            imageUrl: logoUrl,
            size: 40,
            backgroundColor: AmansiColors.surfaceMuted,
            placeholder: AmansiIcons.restaurant,
          ),
          const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                ),
                if (child case final child?) ...[const SizedBox(height: AmansiSpacing.s), child],
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Text(
            total.format(Localizations.localeOf(context).languageCode),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}
