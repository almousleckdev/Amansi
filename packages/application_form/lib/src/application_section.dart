import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'application_form_attempts.dart';

class ApplicationSection extends StatefulWidget {
  const ApplicationSection({super.key, required this.title, required this.children, this.startsOpen = true});

  final String title;
  final List<Widget> children;
  final bool startsOpen;

  @override
  State<ApplicationSection> createState() => _ApplicationSectionState();
}

class _ApplicationSectionState extends State<ApplicationSection> {
  late bool _open = widget.startsOpen;
  int _attempts = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final attempts = ApplicationFormAttempts.of(context);
    if (attempts != _attempts) _open = true;
    _attempts = attempts;
  }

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
