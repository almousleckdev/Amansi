import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../drafts/offer_draft.dart';

class FreeTextField extends StatelessWidget {
  const FreeTextField({super.key, required this.label, required this.hint, required this.field}) : _isName = false;

  const FreeTextField.name({super.key, required this.label, required this.hint, required this.field}) : _isName = true;

  static const _textLines = 3;

  final String label;
  final String hint;
  final TextEditingController field;
  final bool _isName;

  @override
  Widget build(BuildContext context) => ApplicationLabel(
    label: label,
    child: ApplicationTextField(
      controller: field,
      hint: hint,
      maxLines: _isName ? 1 : _textLines,
      inputFormatters: [LengthLimitingTextInputFormatter(_isName ? OfferDraft.longestName : OfferDraft.longestText)],
    ),
  );
}
