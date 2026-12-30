import 'package:flutter/widgets.dart';

import '../../../core/forms/form_draft.dart';

class BookingSeatsDraft extends FormDraft {
  BookingSeatsDraft(int saved) : field = TextEditingController(text: '$saved') {
    markSaved();
    field.addListener(notifyListeners);
  }

  static const most = 500;

  final TextEditingController field;

  int? get seats => int.tryParse(field.text);

  bool get isTooMany => (seats ?? 0) > most;

  @override
  List<Object?> get content => [seats];

  @override
  bool get isComplete => seats != null && !isTooMany;

  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }
}
