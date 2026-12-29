import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/foundation.dart';

class SignInConsentController extends ChangeNotifier {
  final AmansiConsentCheckboxController checkbox = AmansiConsentCheckboxController();

  bool _accepted = false;

  bool get accepted => _accepted;

  set accepted(bool value) {
    if (value == _accepted) return;
    _accepted = value;
    notifyListeners();
  }

  bool require() {
    if (!_accepted) checkbox.promptForConsent();
    return _accepted;
  }

  @override
  void dispose() {
    checkbox.dispose();
    super.dispose();
  }
}
