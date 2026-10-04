import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class BookingSummaryBar extends StatelessWidget {
  const BookingSummaryBar({
    super.key,
    required this.actionLabel,
    required this.onPressed,
    required this.loading,
    this.summary,
    this.hint,
    this.errorText,
  });

  final String actionLabel;
  final VoidCallback? onPressed;
  final bool loading;
  final String? summary;
  final String? hint;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final message = errorText ?? summary ?? hint;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AmansiColors.surface,
        border: Border(top: BorderSide(color: AmansiColors.shimmerBase)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message != null) ...[
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: errorText == null && summary != null ? FontWeight.w700 : FontWeight.w500,
                    color: errorText != null
                        ? AmansiColors.danger
                        : summary != null
                            ? AmansiColors.textPrimary
                            : AmansiColors.textMuted,
                  ),
                ),
                const SizedBox(height: AmansiSpacing.s),
              ],
              SizedBox(
                width: double.infinity,
                child: AmansiButton(label: actionLabel, loading: loading, onPressed: onPressed),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
