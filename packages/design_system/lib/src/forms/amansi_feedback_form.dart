import 'package:flutter/widgets.dart';

import '../adaptive/amansi_button.dart';
import '../cards/amansi_rating_picker.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_input.dart';
import 'amansi_input_style.dart';

class AmansiFeedbackForm extends StatefulWidget {
  const AmansiFeedbackForm({
    super.key,
    required this.withRating,
    required this.hintText,
    required this.sendLabel,
    required this.onSend,
  });

  final bool withRating;
  final String hintText;
  final String sendLabel;
  final Future<void> Function(int? rating, String? message) onSend;

  @override
  State<AmansiFeedbackForm> createState() => _AmansiFeedbackFormState();
}

class _AmansiFeedbackFormState extends State<AmansiFeedbackForm> {
  final _message = TextEditingController();
  int? _rating;
  bool _sending = false;

  bool get _canSend => widget.withRating ? _rating != null : _message.text.trim().isNotEmpty;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final message = _message.text.trim();
    try {
      await widget.onSend(widget.withRating ? _rating : null, message.isEmpty ? null : message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.withRating) ...[
        AmansiRatingPicker(value: _rating, onChanged: (value) => setState(() => _rating = value)),
        const SizedBox(height: AmansiSpacing.m),
      ],
      AmansiInput(
        hintText: widget.hintText,
        controller: _message,
        style: AmansiInputStyle.plain,
        minLines: 5,
        maxLines: 8,
        maxLength: 1000,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: AmansiSpacing.m),
      AmansiButton(label: widget.sendLabel, loading: _sending, onPressed: _canSend ? _send : null),
    ],
  );
}
