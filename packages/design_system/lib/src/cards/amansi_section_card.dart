import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiSectionCard extends StatelessWidget {
  const AmansiSectionCard({super.key, required this.child, this.title, this.subtitle, this.trailing});

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;

  bool get _hasHeader => title != null || trailing != null;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_hasHeader) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        Text(title!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(subtitle!, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: AmansiSpacing.s), trailing!],
              ],
            ),
            const SizedBox(height: AmansiSpacing.m),
          ],
          child,
        ],
      ),
    );
  }
}
