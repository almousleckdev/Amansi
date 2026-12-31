import 'package:flutter/widgets.dart';

import 'english_sign_in_strings.dart';
import 'french_sign_in_strings.dart';

abstract class SignInStrings {
  const SignInStrings();

  static SignInStrings of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en' ? const EnglishSignInStrings() : const FrenchSignInStrings();

  String get phoneHint;
  String get phoneInvalid;
  String get sendCode;
  String get usePassword;
  String get codeTitle;
  String codeSentTo(String phone);
  String get codeIncorrect;
  String get resendCode;
  String resendCodeIn(int seconds);
  String get passwordSignInTitle;
  String get passwordHint;
  String get signIn;
  String get phoneOrPasswordIncorrect;
  String get currentPasswordHint;
  String get currentPasswordIncorrect;
  String get newPasswordHint;
  String get confirmPasswordHint;
  String get passwordTooShort;
  String get passwordsDoNotMatch;
  String get savePassword;
  String get help;
  String get helpTitle;
  String get helpTipCode;
  String get helpTipWait;
  String get helpTipPassword;
  String get helpContactTitle;
  String get callSupport;
  String get whatsappSupport;
  String get emailSupport;
  String get linkFailed;
  String get consentStart;
  String get terms;
  String get consentMiddle;
  String get privacy;
  String get consentEnd;
  String get consentRequired;
  String get signOut;
  String get signOutTitle;
  String get signOutQuestion;
  String get cancel;
  String get languageTitle;
  String get deleteAccount;
  String get deleteAccountTitle;
  String get deleteAccountExplanation;
  String get passwordLabel;
}
