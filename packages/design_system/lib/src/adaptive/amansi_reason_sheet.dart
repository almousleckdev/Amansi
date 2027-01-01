import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../forms/amansi_input.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_button.dart';
import 'amansi_selection_tile.dart';

class AmansiReasonSheet extends StatefulWidget {
  const AmansiReasonSheet({
    super.key,
    required this.title,
    required this.hintText,
    required this.submitLabel,
    required this.maxLength,
    required this.onSubmit,
    this.message,
    this.reasons = const [],
    this.otherReason,
    this.dismissLabel,
    this.onDismiss,
    this.initialText = '',
    this.submitColor = AmansiColors.danger,
  });

  final String title;
  final String? message;
  final List<String> reasons;
  final String? otherReason;
  final String hintText;
  final String submitLabel;
  final String? dismissLabel;
  final VoidCallback? onDismiss;
  final int maxLength;
  final String initialText;
  final Color submitColor;
  final Future<String?> Function(String reason) onSubmit;

  @override
  State<AmansiReasonSheet> createState() => _AmansiReasonSheetState();
}

class _AmansiReasonSheetState extends State<AmansiReasonSheet> {
  static const _separator = '. ';

  late final _controller = TextEditingController(text: widget.initialText);
  String? _chosen;
  String? _error;
  bool _submitting = false;

  bool get _hasChoices => widget.reasons.isNotEmpty;

  String get _prefix {
    final chosen = _chosen;
    return chosen == null || chosen == widget.otherReason ? '' : chosen;
  }

  int get _messageLimit => _prefix.isEmpty ? widget.maxLength : widget.maxLength - _prefix.length - _separator.length;

  String get _reason {
    final whole = [_prefix, _controller.text.trim()].where((part) => part.isNotEmpty).join(_separator);
    return whole.substring(0, math.min(whole.length, widget.maxLength));
  }

  bool get _complete => _reason.isNotEmpty && (!_hasChoices || _chosen != null);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _choose(String reason) => setState(() {
    _chosen = reason;
    _error = null;
  });

  void _write(String text) => setState(() {
    if (text.trim().isNotEmpty) _chosen ??= widget.otherReason;
    _error = null;
  });

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    final error = await widget.onSubmit(_reason);
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final dismissLabel = widget.dismissLabel;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AmansiSpacing.l,
        AmansiSpacing.l,
        AmansiSpacing.l,
        AmansiSpacing.l + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
          ),
          if (message != null) ...[
            const SizedBox(height: AmansiSpacing.xs),
            Text(message, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          ],
          const SizedBox(height: AmansiSpacing.m),
          for (final reason in [...widget.reasons, ?widget.otherReason])
            AmansiSelectionTile(
              title: reason,
              selected: reason == _chosen,
              multiple: false,
              onChanged: _submitting ? null : () => _choose(reason),
            ),
          AmansiInput(
            hintText: widget.hintText,
            controller: _controller,
            autofocus: !_hasChoices,
            maxLength: _messageLimit,
            minLines: 2,
            maxLines: 4,
            errorText: _error,
            onChanged: _write,
          ),
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(
              label: widget.submitLabel,
              loading: _submitting,
              backgroundColor: widget.submitColor,
              onPressed: _complete ? _submit : null,
            ),
          ),
          if (dismissLabel != null) ...[
            const SizedBox(height: AmansiSpacing.s),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(
                label: dismissLabel,
                secondary: true,
                onPressed: _submitting ? null : widget.onDismiss,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
