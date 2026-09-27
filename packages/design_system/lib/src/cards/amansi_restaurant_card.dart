import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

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
      child: InkWell(
        onTap: canOrder ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.s),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: logoUrl != null
                    ? Image.network(logoUrl!, width: 56, height: 56, fit: BoxFit.cover)
                    : Container(
                        width: 56,
                        height: 56,
                        color: AmansiColors.surfaceMuted,
                        child: const Icon(Icons.storefront_outlined),
                      ),
              ),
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
