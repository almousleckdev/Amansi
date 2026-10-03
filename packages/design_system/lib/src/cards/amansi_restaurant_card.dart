import 'package:flutter/material.dart';
import '../adaptive/amansi_tappable.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_logo_image.dart';

class AmansiRestaurantCard extends StatelessWidget {
  const AmansiRestaurantCard({
    super.key,
    required this.name,
    this.logoUrl,
    required this.distanceKm,
    required this.statusText,
    required this.canOrder,
    this.cannotOrderReasonText,
    this.onTap,
  });

  final String name;
  final String? logoUrl;
  final double? distanceKm;
  final String statusText;
  final bool canOrder;
  final String? cannotOrderReasonText;
  final VoidCallback? onTap;

  String get _distanceText => distanceKm != null ? '${distanceKm!.toStringAsFixed(1)} km · ' : '';

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: canOrder ? 1 : 0.5,
      child: AmansiTappable(
        onTap: canOrder ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.s),
          child: Row(
            children: [
              AmansiLogoImage(url: logoUrl, size: 56),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: AmansiSpacing.xs),
                    Text(
                      '$_distanceText$statusText',
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                    ),
                    if (!canOrder && cannotOrderReasonText != null)
                      Text(
                        cannotOrderReasonText!,
                        style: const TextStyle(color: AmansiColors.danger, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
