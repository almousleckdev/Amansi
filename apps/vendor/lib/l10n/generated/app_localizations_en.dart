// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Naddina Restaurant';

  @override
  String get ordersTabLabel => 'Orders';

  @override
  String get menuTabLabel => 'Menu';

  @override
  String get messagesTabLabel => 'Messages';

  @override
  String get restaurantTabLabel => 'Restaurant';

  @override
  String get signInTitle => 'Your kitchen, in your pocket';

  @override
  String get signInDescription =>
      'Sign in with the number of your restaurant account.';

  @override
  String get newPartnerTitle => 'Not a partner yet?';

  @override
  String get newPartnerMessage =>
      'Register your restaurant on the Naddina website.';

  @override
  String get registerAction => 'Register my restaurant';

  @override
  String get notRegisteredTitle => 'No restaurant for this number';

  @override
  String get notRegisteredMessage =>
      'This number is not linked to any restaurant. Register your restaurant on the Naddina website, or sign in with another number.';

  @override
  String get otherNumberAction => 'Use another number';

  @override
  String get firstPasswordTitle => 'Choose your own password';

  @override
  String get firstPasswordDescription =>
      'You are using a temporary password. Set your own to continue.';

  @override
  String get newPasswordUnchanged =>
      'Choose a password different from the current one';

  @override
  String get waitingTitle => 'Your application is being reviewed';

  @override
  String waitingMessage(String name) {
    return 'Our team is checking the details and documents of $name.';
  }

  @override
  String get stillWaitingMessage => 'Your application is still being reviewed.';

  @override
  String get checkStatusAction => 'Check now';

  @override
  String get rejectedTitle => 'Application not approved';

  @override
  String rejectedMessage(String name) {
    return 'The application for $name was not approved.';
  }

  @override
  String get resubmitMessage =>
      'Your account is kept. Fix your application in your restaurant space on the web, then send it back.';

  @override
  String get finalDecisionMessage =>
      'This decision is final. Contact us if you think this is a mistake.';

  @override
  String get suspendedTitle => 'Restaurant suspended';

  @override
  String suspendedMessage(String name) {
    return '$name is suspended on Naddina. Contact us for the next steps.';
  }

  @override
  String get deactivatedTitle => 'Restaurant deactivated';

  @override
  String deactivatedMessage(String name) {
    return '$name has been deactivated and can no longer operate on Naddina.';
  }

  @override
  String get deletedTitle => 'Restaurant removed';

  @override
  String deletedMessage(String name) {
    return '$name has been removed from Naddina. Contact us if you think this is a mistake.';
  }

  @override
  String get reasonTitle => 'Reason';

  @override
  String get contactAction => 'Contact Naddina';

  @override
  String get logoutAction => 'Log out';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to log out?';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get retryAction => 'Try again';

  @override
  String get accountClosedMessage =>
      'This account no longer has access to the restaurant. Contact your manager or Naddina.';

  @override
  String get passwordNotSetMessage =>
      'This account has no password yet. Sign in with a code.';
}
