import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_consent_checkbox_controller.dart';

class AmansiConsentCheckbox extends StatefulWidget {
  const AmansiConsentCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.controller,
    this.promptMessage,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;
  final InlineSpan label;
  final AmansiConsentCheckboxController? controller;
  final String? promptMessage;

  @override
  State<AmansiConsentCheckbox> createState() => _AmansiConsentCheckboxState();
}

class _AmansiConsentCheckboxState extends State<AmansiConsentCheckbox> {
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onPrompt);
  }

  @override
  void didUpdateWidget(AmansiConsentCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onPrompt);
      widget.controller?.addListener(_onPrompt);
    }
    if (widget.value && _showError) {
      _showError = false;
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onPrompt);
    super.dispose();
  }

  void _onPrompt() {
    if (!widget.value && mounted) {
      setState(() {
        _showError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Checkbox.adaptive(
              value: widget.value,
              onChanged: (val) {
                if (val == true && _showError) {
                  setState(() => _showError = false);
                }
                widget.onChanged(val);
              },
              isError: _showError,
              activeColor: AmansiColors.primary,
              checkColor: AmansiColors.surface,
            ),
            Expanded(child: Text.rich(widget.label)),
          ],
        ),
        if (_showError && widget.promptMessage != null)
          Padding(
            padding: const EdgeInsets.only(left: 48.0, top: 4.0),
            child: Text(
              widget.promptMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
