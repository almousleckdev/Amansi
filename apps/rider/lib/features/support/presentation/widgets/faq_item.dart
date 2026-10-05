import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class FaqItem extends StatefulWidget {
  const FaqItem({super.key, required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  State<FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<FaqItem> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AmansiTappable(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.m),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.question,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.primary),
                  ),
                ),
                AmansiIcon(
                  _open ? AmansiIcons.chevronDown : AmansiIcons.chevronRight,
                  size: 20,
                  color: AmansiColors.textMuted,
                ),
              ],
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
            child: Text(
              widget.answer,
              style: const TextStyle(fontSize: 15, height: 1.4, color: AmansiColors.textMuted),
            ),
          ),
      ],
    );
  }
}
