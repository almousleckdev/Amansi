// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Amansi';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get networkError =>
      'Couldn\'t connect. Check your internet connection.';

  @override
  String get rateLimited => 'Too many attempts. Try again in a few minutes.';

  @override
  String get accountBlocked =>
      'Your account has been blocked. Contact support.';

  @override
  String get accountDeleted =>
      'This account has been deleted. Contact support.';

  @override
  String get sessionExpired => 'Your session expired. Please sign in again.';

  @override
  String get defaultAddressBadge => 'Default';

  @override
  String get editAction => 'Edit';

  @override
  String get deleteAction => 'Delete';

  @override
  String get makeDefaultAction => 'Make default';

  @override
  String get deliverHereAction => 'Deliver here';

  @override
  String get labelHome => 'Home';

  @override
  String get labelOffice => 'Office';

  @override
  String get labelCustom => 'Custom';

  @override
  String get myAddressesTitle => 'My addresses';

  @override
  String get noSavedAddressesYet => 'No saved addresses yet';

  @override
  String get addAddressAction => 'Add address';

  @override
  String get deleteAddressConfirmTitle => 'Delete this address?';

  @override
  String get deleteAddressConfirmContent => 'This cannot be undone.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get locationPermissionRationale =>
      'Amansi uses your location to find you faster.';

  @override
  String get tryAgainAction => 'Try again';

  @override
  String get openSettingsAction => 'Open settings';

  @override
  String get gpsDisabledMessage => 'GPS is turned off.';

  @override
  String get locationUnavailableMessage => 'Location unavailable.';

  @override
  String get searchAddressHint => 'Search for an address';

  @override
  String get searchUnavailableMessage => 'Search is unavailable right now.';

  @override
  String get newAddressTitle => 'New address';

  @override
  String get editAddressTitle => 'Edit address';

  @override
  String get recipientNameHint => 'Recipient name';

  @override
  String get recipientPhoneHint => 'Recipient phone';

  @override
  String get landmarkHint => 'Landmark';

  @override
  String get streetHint => 'Street';

  @override
  String get neighborhoodHint => 'Neighborhood';

  @override
  String get cityHint => 'City';

  @override
  String get buildingDetailsHint => 'Building, floor, door';

  @override
  String get deliveryNoteHint => 'Delivery instructions';

  @override
  String get customLabelHint => 'Address name';

  @override
  String get saveAction => 'Save';

  @override
  String get addressLimitReached =>
      'You\'ve reached the 10 saved addresses limit. Delete one to add another.';

  @override
  String get setActiveAddressTitle => 'Set as active delivery address?';

  @override
  String get setActiveAddressContent =>
      'Your next orders will be delivered to this address.';

  @override
  String get setActiveAddressConfirm => 'Yes';

  @override
  String get setActiveAddressCancel => 'Not now';

  @override
  String get logInAgainAction => 'Log in again';

  @override
  String get authWelcomeTitle => 'Welcome to Amansi';

  @override
  String get phoneNumberHint => 'Enter your phone number';

  @override
  String get phoneAutoCreateHint =>
      'An Amansi account will be created automatically if this number isn\'t already registered.';

  @override
  String get consentAgreementPrefix => 'I have read and agree to the ';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get consentAgreementMiddle => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get consentAgreementSuffix => '.';

  @override
  String get consentPromptMessage => 'Please agree to the terms first';

  @override
  String get sendCodeButton => 'Send code';

  @override
  String get passwordLoginLink => 'Log in with password';

  @override
  String get otpLoginLink => 'Log in with code';

  @override
  String get troubleLink => 'Having trouble?';

  @override
  String get orContinueWith => 'Or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get invalidPhoneNumber => 'Please enter a valid phone number';

  @override
  String get otpTitle => 'Enter verification code';

  @override
  String otpSentTo(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String resendCodeCountdown(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get otpIncorrect => 'Incorrect code';

  @override
  String get otpExpired => 'Code expired. Please request a new one.';

  @override
  String get passwordLoginTitle => 'Log in with password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get loginButton => 'Log in';

  @override
  String get incorrectPhoneOrPassword => 'Incorrect phone number or password';

  @override
  String get setPasswordTitle => 'Create a password';

  @override
  String get setPasswordDescription =>
      'Add a password to log in faster next time. You can also skip this step.';

  @override
  String get newPasswordHint => 'New password';

  @override
  String get confirmPasswordHint => 'Confirm password';

  @override
  String get passwordsDoNotMatch => 'Passwords don\'t match';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get savePasswordButton => 'Save';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get linkPhoneTitle => 'Verify your number';

  @override
  String get linkPhoneDescription =>
      'To continue, please verify your phone number.';
}
