import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class CorrectionDocumentTile extends StatelessWidget {
  const CorrectionDocumentTile({
    super.key,
    required this.title,
    required this.statusLabel,
    required this.actionLabel,
    required this.uploaded,
    required this.uploading,
    required this.onTap,
  });

  final String title;
  final String statusLabel;
  final String actionLabel;
  final bool uploaded;
  final bool uploading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: uploaded ? AmansiColors.primary : Colors.red.shade200),
      ),
      child: AmansiListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          statusLabel,
          style: TextStyle(fontSize: 12, color: uploaded ? AmansiColors.textMuted : Colors.red),
        ),
        trailing: uploading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator.adaptive(strokeWidth: 2))
            : Text(
                actionLabel,
                style: const TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w600),
              ),
        onTap: uploading ? null : onTap,
      ),
    );
  }
}
