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
  String get accountRemoved =>
      'This account has been removed. Please contact support.';

  @override
  String get networkError =>
      'Couldn\'t connect. Check your internet connection.';

  @override
  String get rateLimited => 'Too many attempts. Try again in a few minutes.';

  @override
  String get authWelcomeTitle => 'Welcome, Rider!';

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

  @override
  String get featureComingSoonMessage => 'This feature is coming soon';

  @override
  String get homeTabLabel => 'Home';

  @override
  String get ordersTabLabel => 'Orders';

  @override
  String get earningsTabLabel => 'Earnings';

  @override
  String get profileTabLabel => 'Profile';

  @override
  String get riderTagline => 'Delivery • Fast • Reliable';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get goOnlineAction => 'Go online';

  @override
  String get goOfflineAction => 'Go offline';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get newDeliveryOffer => 'New delivery offer';

  @override
  String get acceptAction => 'Accept';

  @override
  String get declineAction => 'Decline';

  @override
  String get estimatedEarning => 'Estimated earning';

  @override
  String get todayTitle => 'Today';

  @override
  String get deliveriesStat => 'Deliveries';

  @override
  String get earningsStat => 'Earnings';

  @override
  String get hoursOnlineStat => 'Hours online';

  @override
  String onlineDuration(int hours, String minutes) {
    return '${hours}h $minutes';
  }

  @override
  String distanceAndMinutes(String distance, int minutes) {
    return '$distance km • $minutes min';
  }

  @override
  String get noOffersTitle => 'No requests yet';

  @override
  String get noOffersMessage => 'Stay online to receive new deliveries.';

  @override
  String get offlineTitle => 'You are offline';

  @override
  String get offlineMessage => 'Go online to receive deliveries.';

  @override
  String get activeDeliveryTitle => 'Delivery in progress';

  @override
  String activeDeliveryReference(String reference) {
    return '#$reference';
  }

  @override
  String get viewAction => 'View';

  @override
  String get locationPermissionDenied => 'Allow location access to go online.';

  @override
  String get locationPermissionBlocked =>
      'Location is turned off for Amansi. Turn it on in settings.';

  @override
  String get locationServiceOff =>
      'Turn on your phone\'s location to go online.';

  @override
  String get openSettingsAction => 'Settings';

  @override
  String get errorDriverNotApproved =>
      'Your account has not been approved yet.';

  @override
  String get errorDriverOnDelivery =>
      'Finish the current delivery before going offline.';

  @override
  String get errorOfferUnavailable => 'This request is no longer available.';

  @override
  String get errorDriverNotAvailable =>
      'You are not available for this delivery.';

  @override
  String get errorDeliveryStateConflict =>
      'This delivery has changed. It was refreshed.';

  @override
  String get errorWrongDeliveryCode =>
      'The code is wrong. Ask the customer for it again.';

  @override
  String get errorDeliveryCodeLocked =>
      'Too many wrong codes. Contact support to finish this delivery.';

  @override
  String get errorDeliveryNotReleasable =>
      'This delivery can no longer be given up.';

  @override
  String get errorSessionExpired => 'Your session expired. Sign in again.';

  @override
  String get errorForbidden => 'You do not have access to this action.';

  @override
  String get retryAction => 'Try again';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get timeRemaining => 'Time left';

  @override
  String get clientLabel => 'Customer';

  @override
  String get deliveryFeeLabel => 'Delivery fee';

  @override
  String get totalEarningLabel => 'Estimated total earning';

  @override
  String get offerExpiredMessage => 'This request has expired.';

  @override
  String get closeTooltip => 'Close';

  @override
  String get backTooltip => 'Back';

  @override
  String get deliveryInProgressStatus => 'In progress';

  @override
  String get stepEnRoute => 'On the way';

  @override
  String get stepPickup => 'Pickup';

  @override
  String get stepDelivering => 'Delivering';

  @override
  String get stepDone => 'Done';

  @override
  String get restaurantLabel => 'Restaurant';

  @override
  String get callAction => 'Call';

  @override
  String get callFailed => 'Could not start the call.';

  @override
  String get deliveryInstructionsTitle => 'Delivery instructions';

  @override
  String get startToRestaurantAction => 'Head to the restaurant';

  @override
  String get arrivedAtRestaurantAction => 'Arrived at the restaurant';

  @override
  String get orderPickedUpAction => 'Order picked up';

  @override
  String get startToCustomerAction => 'Head to the customer';

  @override
  String get arrivedAtCustomerAction => 'Arrived at the customer';

  @override
  String get completeDeliveryAction => 'Complete delivery';

  @override
  String get deliveryCodeTitle => 'Delivery code';

  @override
  String get deliveryCodeMessage => 'Ask the customer for the 4-digit code.';

  @override
  String get deliveryCodeHint => 'Code';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get deliveryCompletedTitle => 'Delivery completed';

  @override
  String deliveryCompletedMessage(String amount) {
    return 'You earned $amount.';
  }

  @override
  String get okAction => 'OK';

  @override
  String get giveUpDeliveryAction => 'Give up delivery';

  @override
  String get giveUpReasonTitle => 'Why are you giving up?';

  @override
  String get giveUpReasonHint => 'Reason';

  @override
  String get navigationAction => 'Navigation';

  @override
  String get enRouteToCustomerTitle => 'On the way to the customer';

  @override
  String get enRouteToRestaurantTitle => 'On the way to the restaurant';

  @override
  String get orderDetailsTitle => 'Order details';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get locateAction => 'My location';

  @override
  String get ordersTitle => 'Orders';

  @override
  String get tabActive => 'Active';

  @override
  String get tabCompleted => 'Completed';

  @override
  String get tabCancelled => 'Cancelled';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get noActiveDeliveries => 'No delivery in progress.';

  @override
  String get noActiveDeliveriesHint => 'Stay online to receive new deliveries.';

  @override
  String get noCompletedDeliveries => 'No completed deliveries yet.';

  @override
  String get noCancelledDeliveries => 'No cancelled deliveries.';

  @override
  String get loadMoreFailed => 'Could not load more.';
}
