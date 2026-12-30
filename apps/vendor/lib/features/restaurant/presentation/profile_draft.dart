import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../core/forms/email_address.dart';
import '../../../core/forms/form_draft.dart';
import '../data/business_details.dart';

class ProfileDraft extends FormDraft {
  ProfileDraft(this._saved)
    : name = TextEditingController(text: _saved.displayName),
      description = TextEditingController(text: _saved.description),
      phone = TextEditingController(text: localDigitsOf(_saved.phoneNumber)),
      email = TextEditingController(text: _saved.email) {
    markSaved();
    for (final field in _fields) {
      field.addListener(notifyListeners);
    }
  }

  static const longestName = 120;
  static const longestDescription = 1000;
  static const _shortestName = 2;

  final BusinessDetails _saved;
  final TextEditingController name;
  final TextEditingController description;
  final TextEditingController phone;
  final TextEditingController email;

  List<TextEditingController> get _fields => [name, description, phone, email];

  bool get _phoneUnchanged => phone.text == localDigitsOf(_saved.phoneNumber);

  bool get phoneIsWrong => !_phoneUnchanged && !isValidMaliPhoneDigits(phone.text);

  bool get emailIsWrong => !isValidEmailAddress(email.text);

  @override
  List<Object?> get content => [for (final field in _fields) field.text.trim()];

  @override
  bool get isComplete => name.text.trim().length >= _shortestName && !phoneIsWrong && !emailIsWrong;

  BusinessDetails get details {
    final text = description.text.trim();
    return BusinessDetails(
      displayName: name.text.trim(),
      description: text.isEmpty ? null : text,
      phoneNumber: _phoneUnchanged ? _saved.phoneNumber : toE164(phone.text),
      email: email.text.trim(),
    );
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }
}
