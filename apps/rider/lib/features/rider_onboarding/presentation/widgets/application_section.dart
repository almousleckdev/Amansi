import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ApplicationSection extends StatefulWidget {
  const ApplicationSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  State<ApplicationSection> createState() => _ApplicationSectionState();
}

class _ApplicationSectionState extends State<ApplicationSection> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: AmansiTappable(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.m),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AmansiColors.textPrimary,
                      ),
                    ),
                  ),
                  AmansiIcon(_open ? AmansiIcons.chevronDown : AmansiIcons.chevronRight, color: AmansiColors.textMuted),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          for (final child in widget.children)
            Padding(
              padding: const EdgeInsets.only(bottom: AmansiSpacing.s + 2),
              child: child,
            ),
      ],
    );
  }
}
