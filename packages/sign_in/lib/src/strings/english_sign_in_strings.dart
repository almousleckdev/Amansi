import 'sign_in_strings.dart';

class EnglishSignInStrings extends SignInStrings {
  const EnglishSignInStrings();

  @override
  String get phoneHint => 'Enter your phone number';
  @override
  String get phoneInvalid => 'Please enter a valid phone number';
  @override
  String get sendCode => 'Send code';
  @override
  String get usePassword => 'Log in with password';
  @override
  String get codeTitle => 'Enter verification code';
  @override
  String codeSentTo(String phone) => 'Code sent to $phone';
  @override
  String get codeIncorrect => 'Incorrect code';
  @override
  String get resendCode => 'Resend code';
  @override
  String resendCodeIn(int seconds) => 'Resend in ${seconds}s';
  @override
  String get passwordSignInTitle => 'Log in with password';
  @override
  String get passwordHint => 'Enter your password';
  @override
  String get signIn => 'Log in';
  @override
  String get phoneOrPasswordIncorrect => 'Incorrect phone number or password';
  @override
  String get currentPasswordHint => 'Current password';
  @override
  String get currentPasswordIncorrect => 'Your current password is incorrect';
  @override
  String get newPasswordHint => 'New password';
  @override
  String get confirmPasswordHint => 'Confirm password';
  @override
  String get passwordTooShort => 'Password must be at least 8 characters';
  @override
  String get passwordsDoNotMatch => "Passwords don't match";
  @override
  String get savePassword => 'Save';
  @override
  String get help => 'Having trouble?';
  @override
  String get helpTitle => 'Having trouble signing in?';
  @override
  String get helpTipCode => 'Check that the number has 8 digits and is the one on your SIM card.';
  @override
  String get helpTipWait => 'The code can take up to a minute. You can ask for a new one after the countdown.';
  @override
  String get helpTipPassword => 'Forgot your password? Sign in with a code instead.';
  @override
  String get helpContactTitle => 'Talk to us';
  @override
  String get callSupport => 'Call Naddina';
  @override
  String get whatsappSupport => 'Write on WhatsApp';
  @override
  String get emailSupport => 'Send an email';
  @override
  String get linkFailed => 'Could not open the link.';
  @override
  String get consentStart => 'I have read and agree to the ';
  @override
  String get terms => 'Terms of Service';
  @override
  String get consentMiddle => ' and ';
  @override
  String get privacy => 'Privacy Policy';
  @override
  String get consentEnd => '.';
  @override
  String get consentRequired => 'Please agree to the terms first';
  @override
  String get signOut => 'Log out';
  @override
  String get signOutTitle => 'Log out?';
  @override
  String get signOutQuestion => 'Are you sure you want to log out?';
  @override
  String get cancel => 'Cancel';
  @override
  String get languageTitle => 'Language';
  @override
  String get deleteAccount => 'Delete account';
  @override
  String get deleteAccountTitle => 'Delete your account?';
  @override
  String get deleteAccountExplanation =>
      'This permanently erases your account and personal data. Enter your password to confirm. This cannot be undone.';
  @override
  String get passwordLabel => 'Password';
}
