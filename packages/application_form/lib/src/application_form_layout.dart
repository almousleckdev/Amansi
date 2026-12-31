import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'application_form_attempts.dart';
import 'application_problem_spot.dart';

class ApplicationFormLayout extends StatefulWidget {
  const ApplicationFormLayout({
    super.key,
    required this.children,
    required this.submitLabel,
    required this.onSubmit,
    this.complete = true,
    this.onIncomplete,
    this.saving = false,
    this.footer,
  });

  final List<Widget> children;
  final String submitLabel;
  final VoidCallback? onSubmit;
  final bool complete;
  final VoidCallback? onIncomplete;
  final bool saving;
  final Widget? footer;

  @override
  State<ApplicationFormLayout> createState() => _ApplicationFormLayoutState();
}

class _ApplicationFormLayoutState extends State<ApplicationFormLayout> {
  static const _scrollDuration = Duration(milliseconds: 300);
  static const _problemPosition = 0.2;

  int _attempts = 0;

  void _submit() {
    FocusScope.of(context).unfocus();
    if (widget.complete) {
      widget.onSubmit?.call();
      return;
    }
    setState(() => _attempts++);
    widget.onIncomplete?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showFirstProblem());
  }

  void _showFirstProblem() {
    if (!mounted) return;
    Element? first;
    void visit(Element element) {
      if (first != null) return;
      final widget = element.widget;
      if (widget is ApplicationProblemSpot && widget.present) {
        first = element;
        return;
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    final problem = first;
    if (problem == null) return;
    Scrollable.ensureVisible(problem, alignment: _problemPosition, duration: _scrollDuration, curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => FocusScope.of(context).unfocus(),
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AmansiSpacing.m,
        AmansiSpacing.s,
        AmansiSpacing.m,
        AmansiSpacing.l + MediaQuery.paddingOf(context).bottom,
      ),
      child: ApplicationFormAttempts(
        count: _attempts,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...widget.children,
            const SizedBox(height: AmansiSpacing.m),
            AmansiButton(
              label: widget.submitLabel,
              pill: true,
              backgroundColor: AmansiColors.accent,
              foregroundColor: AmansiColors.textPrimary,
              loading: widget.saving,
              onPressed: widget.onSubmit == null ? null : _submit,
            ),
            if (widget.footer case final footer?) ...[const SizedBox(height: AmansiSpacing.s), footer],
          ],
        ),
      ),
    ),
  );
}
