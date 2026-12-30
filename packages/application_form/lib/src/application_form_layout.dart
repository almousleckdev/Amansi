import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ApplicationFormLayout extends StatelessWidget {
  const ApplicationFormLayout({
    super.key,
    required this.children,
    required this.submitLabel,
    required this.onSubmit,
    this.saving = false,
  });

  final List<Widget> children;
  final String submitLabel;
  final VoidCallback? onSubmit;
  final bool saving;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => FocusScope.of(context).unfocus(),
    child: ListView(
      padding: EdgeInsets.fromLTRB(
        AmansiSpacing.m,
        AmansiSpacing.s,
        AmansiSpacing.m,
        AmansiSpacing.l + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        ...children,
        const SizedBox(height: AmansiSpacing.m),
        AmansiButton(
          label: submitLabel,
          pill: true,
          backgroundColor: AmansiColors.accent,
          foregroundColor: AmansiColors.textPrimary,
          loading: saving,
          onPressed: onSubmit,
        ),
      ],
    ),
  );
}
