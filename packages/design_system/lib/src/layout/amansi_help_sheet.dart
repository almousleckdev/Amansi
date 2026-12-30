import 'package:flutter/material.dart';

import '../adaptive/amansi_button.dart';
import '../cards/amansi_menu_row.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_help_action.dart';
import 'amansi_help_contact.dart';

class AmansiHelpSheet extends StatelessWidget {
  const AmansiHelpSheet({
    super.key,
    required this.title,
    required this.tips,
    required this.contacts,
    this.contactTitle,
    this.shortcut,
  });

  final String title;
  final List<String> tips;
  final String? contactTitle;
  final List<AmansiHelpContact> contacts;
  final AmansiHelpAction? shortcut;

  Widget _tip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7, right: AmansiSpacing.s),
            child: SizedBox(
              width: 5,
              height: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AmansiColors.primary, shape: BoxShape.circle),
              ),
            ),
          ),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AmansiSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          if (tips.isNotEmpty) const SizedBox(height: AmansiSpacing.m),
          ...tips.map(_tip),
          if (shortcut != null) ...[
            const SizedBox(height: AmansiSpacing.xs),
            AmansiButton(label: shortcut!.label, secondary: true, onPressed: shortcut!.onPressed),
          ],
          if (contactTitle case final contactTitle?) ...[
            const SizedBox(height: AmansiSpacing.m),
            Text(contactTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: AmansiSpacing.xs),
          for (final contact in contacts)
            AmansiMenuRow(icon: contact.icon, title: contact.label, subtitle: contact.detail, onTap: contact.onPressed),
        ],
      ),
    );
  }
}
