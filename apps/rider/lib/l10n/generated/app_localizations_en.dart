// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Naddina Rider';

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
      'An Naddina account will be created automatically if this number isn\'t already registered.';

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
  String get refreshTooltip => 'Refresh';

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
      'Location is turned off for Naddina. Turn it on in settings.';

  @override
  String get locationServiceOff =>
      'Turn on your phone\'s location to go online.';

  @override
  String get onlineNoticeTitle => 'You are online';

  @override
  String get onlineNoticeText => 'You will receive nearby orders.';

  @override
  String get trackingNoticeTitle => 'Delivery in progress';

  @override
  String get trackingNoticeText =>
      'Naddina is sharing your position with the customer and the restaurant.';

  @override
  String get locationProblemMocked =>
      'Your phone reports a simulated location. Turn off mock locations to keep working.';

  @override
  String get locationProblemClock =>
      'The date and time of your phone are wrong. Turn on automatic date and time.';

  @override
  String get batteryAdviceTitle => 'Stay reachable';

  @override
  String get batteryAdviceBody =>
      'Some phones close apps to save battery. To receive orders with the screen off, open Naddina\'s settings, tap Battery and choose Unrestricted.';

  @override
  String get batteryAdviceOpenSettings => 'Open settings';

  @override
  String get batteryAdviceLater => 'Later';

  @override
  String get locationDisclosureTitle => 'Share your position';

  @override
  String get locationDisclosureBody =>
      'While you are online and during a delivery, Naddina uses your phone\'s location, even when the app is closed or the screen is off, so the customer and the restaurant can follow your delivery. Your position is shared only during deliveries and is never kept as a history.';

  @override
  String get locationDisclosureAccept => 'I understand';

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
  String get deliveryCodeLockedTitle => 'Delivery code locked';

  @override
  String get deliveryCodeLockedChatSupport => 'Chat with Naddina Support';

  @override
  String get deliveryCodeLockedCallSupport => 'Call support';

  @override
  String get errorDeliveryCodeLocked =>
      'Too many wrong codes. Contact support to finish this delivery.';

  @override
  String get errorNotAtPickup =>
      'You are not at the restaurant yet. Get closer to confirm your arrival.';

  @override
  String get errorNotAtDropoff =>
      'You are not at the delivery address yet. Get closer to confirm your arrival.';

  @override
  String get errorLocationUnavailable =>
      'Your location is not available. Check that location sharing is on.';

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
  String get ordersSwipeDetails => 'Details';

  @override
  String get ordersSwipeDelete => 'Delete';

  @override
  String get historyRemoveTitle => 'Remove this delivery?';

  @override
  String get historyRemoveMessage =>
      'It disappears from your list. Your earnings are not affected.';

  @override
  String get historyRemoveAction => 'Remove';

  @override
  String get historyRemovedMessage => 'Delivery removed';

  @override
  String get deliveryDetailsTitle => 'Delivery details';

  @override
  String get deliveryDetailsItems => 'Items';

  @override
  String get deliveryDetailsRestaurant => 'Restaurant';

  @override
  String get deliveryDetailsDropoff => 'Drop-off';

  @override
  String get deliveryDetailsDistance => 'Distance';

  @override
  String get deliveryDetailsEarning => 'Your earning';

  @override
  String get deliveryDetailsAccepted => 'Accepted';

  @override
  String get deliveryDetailsEnded => 'Finished';

  @override
  String get deliveryDetailsReason => 'Reason';

  @override
  String get chatAction => 'Message';

  @override
  String get chatTooltip => 'Messages';

  @override
  String get chatUnavailableMessage => 'This chat is not available right now.';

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
  String get offerMissedMessage => 'Oops! You missed an order.';

  @override
  String get offerRingTitle => 'New delivery';

  @override
  String get offerRingMessage =>
      'A delivery is waiting for you. Reply quickly.';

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
  String get arrivalProofAction => 'Arrived, confirm with proof';

  @override
  String get arrivalProofTitle => 'Confirm your arrival';

  @override
  String get arrivalProofMessage =>
      'Take a photo at the customer\'s place and enter their 4-digit code. The delivery will be finished.';

  @override
  String get arrivalProofPhotoTake => 'Take the photo';

  @override
  String get arrivalProofPhotoRetake => 'Retake the photo';

  @override
  String get arrivalProofCameraFailed =>
      'The camera is not available. Allow it in the phone settings.';

  @override
  String get errorNationalIdTaken =>
      'This ID number is already used by another rider.';

  @override
  String get errorPlateTaken =>
      'This plate number is already used by another rider.';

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

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get earningsToday => 'Today\'s earnings';

  @override
  String get earningsWeek => 'This week\'s earnings';

  @override
  String get earningsMonth => 'This month\'s earnings';

  @override
  String deliveriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deliveries',
      one: '$count delivery',
    );
    return '$_temp0';
  }

  @override
  String get periodToday => 'Today';

  @override
  String get periodWeek => 'This week';

  @override
  String get periodMonth => 'This month';

  @override
  String get availableBalance => 'Available balance';

  @override
  String get withdrawAction => 'Withdraw';

  @override
  String get deliveryEarnings => 'Delivery earnings';

  @override
  String get pendingBalance => 'Pending balance';

  @override
  String get transactionHistory => 'Transaction history';

  @override
  String transactionDelivery(String reference) {
    return 'Delivery #$reference';
  }

  @override
  String transactionTip(String reference) {
    return 'Tip · #$reference';
  }

  @override
  String earningsTipsLabel(String amount) {
    return 'Tips $amount';
  }

  @override
  String get notificationTipTitle => 'Tip received';

  @override
  String notificationTipBody(String reference, String amount) {
    return 'Delivery #$reference • $amount';
  }

  @override
  String get transactionWithdrawal => 'Withdrawal';

  @override
  String get withdrawalRequested => 'Pending';

  @override
  String get withdrawalPaid => 'Paid';

  @override
  String get withdrawalRejected => 'Rejected';

  @override
  String get noEarningsTitle => 'No earnings yet.';

  @override
  String get noEarningsMessage =>
      'Complete your first delivery to start earning.';

  @override
  String get withdrawalTitle => 'Withdraw earnings';

  @override
  String get amountToWithdraw => 'Amount to withdraw';

  @override
  String get otherAmount => 'Other amount';

  @override
  String get requestWithdrawalAction => 'Request a withdrawal';

  @override
  String paidViaProvider(String provider) {
    return 'Payment will be made through $provider';
  }

  @override
  String get withdrawalSentMessage => 'Withdrawal request sent.';

  @override
  String withdrawalMinimum(String amount) {
    return 'Minimum amount: $amount';
  }

  @override
  String get errorWithdrawalBelowMinimum =>
      'The amount is below the minimum withdrawal.';

  @override
  String get errorInsufficientBalance =>
      'The amount is above your available balance.';

  @override
  String get errorPayoutAccountRequired => 'Add a payout account first.';

  @override
  String get payoutAccountTitle => 'Payout account';

  @override
  String get connectedStatus => 'Connected';

  @override
  String get accountLabel => 'Account';

  @override
  String get editAction => 'Edit';

  @override
  String get addPayoutAccountAction => 'Add an account';

  @override
  String get payoutAccountHint => 'Account email or identifier';

  @override
  String get payoutCodeHint => '4-digit code';

  @override
  String get payoutSendCode => 'Send me a code';

  @override
  String get payoutCodeSent => 'We sent a code by SMS to your phone.';

  @override
  String get errorPayoutAccountRecentlyChanged =>
      'Your payout account was changed recently. Withdrawals to it open after 24 hours.';

  @override
  String get saveAction => 'Save';

  @override
  String get payoutTestModeNote => 'Test mode: no real payment is made.';

  @override
  String get noPayoutAccount => 'No payout account';

  @override
  String get profileTitle => 'My profile';

  @override
  String get myVehicle => 'My vehicle';

  @override
  String vehicleSummary(String type, String plate) {
    return '$type • Plate $plate';
  }

  @override
  String get vehicleBicycle => 'Bicycle';

  @override
  String get vehicleMotorcycle => 'Motorbike';

  @override
  String get vehicleCar => 'Car';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get documentsVerified => 'Verified';

  @override
  String get documentsPending => 'Under review';

  @override
  String get availabilityTitle => 'Availability';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get languageTitle => 'Language';

  @override
  String get helpAndSupport => 'Help and support';

  @override
  String get termsTitle => 'Terms of use';

  @override
  String get linkOpenFailedMessage =>
      'Could not open the link. Check your connection and try again.';

  @override
  String get logoutAction => 'Log out';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to log out?';

  @override
  String get deleteAccountAction => 'Delete account';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmMessage =>
      'This permanently erases your account and personal data: your name, phone number, identity and vehicle documents, photos, messages and payout details. Your past deliveries and payments stay in anonymous form for accounting. This cannot be undone.';

  @override
  String get deleteAccountPasswordMessage =>
      'This permanently erases your account and personal data. Enter your password to confirm. This cannot be undone.';

  @override
  String get deleteAccountPasswordLabel => 'Password';

  @override
  String get errorPasswordConfirmationFailed =>
      'The password is incorrect. Your account was not deleted.';

  @override
  String get errorDeleteBlockedActiveDelivery =>
      'You can\'t delete your account while a delivery is in progress. Finish it first, then try again.';

  @override
  String get errorDeleteBlockedUnpaidEarnings =>
      'You can\'t delete your account while earnings are waiting to be paid out. Withdraw your balance and wait for pending withdrawals to be paid, then try again.';

  @override
  String get guestSignInAction => 'Sign in or apply';

  @override
  String get guestHomeTitle => 'Earn money delivering with Naddina';

  @override
  String get guestHomeSubtitle =>
      'Choose your hours, deliver meals around you and withdraw your earnings.';

  @override
  String get guestStepApply =>
      'Apply with your phone number and your documents';

  @override
  String get guestStepReview => 'Our team checks your application';

  @override
  String get guestStepEarn => 'Go online, accept deliveries and get paid';

  @override
  String get guestOrdersTitle => 'Your deliveries will appear here';

  @override
  String get guestOrdersMessage =>
      'Sign in to see the deliveries you have made.';

  @override
  String get guestEarningsTitle => 'Your earnings will appear here';

  @override
  String get guestEarningsMessage =>
      'Sign in to follow your balance and withdraw your earnings.';

  @override
  String get guestProfileTitle => 'Welcome to Naddina';

  @override
  String get guestProfileMessage => 'Sign in or apply to become a rider.';

  @override
  String get editProfileTitle => 'Edit my profile';

  @override
  String get editProfileRow => 'Edit my profile';

  @override
  String get profilePhotoChangeAction => 'Change photo';

  @override
  String get photoFromCamera => 'Take a photo';

  @override
  String get photoFromGallery => 'Choose from gallery';

  @override
  String get profileLocationTitle => 'Where you work';

  @override
  String get cityLabel => 'City';

  @override
  String get profileVehicleTitle => 'Vehicle';

  @override
  String get vehicleColorLabel => 'Vehicle colour';

  @override
  String get emergencyContactTitle => 'Emergency contact';

  @override
  String get emergencyNameLabel => 'Name';

  @override
  String get emergencyRelationshipLabel => 'Relationship';

  @override
  String get emergencyPhoneLabel => 'Phone number';

  @override
  String get emergencyAddressLabel => 'Address (optional)';

  @override
  String get profileSavedMessage => 'Profile updated';

  @override
  String get photoUpdatedMessage => 'Photo updated';

  @override
  String get checkedInfoTitle => 'Checked by Naddina';

  @override
  String get checkedInfoNote =>
      'Your name, ID, vehicle type, plate number and documents were checked by our team. To change them, send a request and we will check the new details.';

  @override
  String get checkedNameLabel => 'Name';

  @override
  String get checkedPhoneLabel => 'Phone';

  @override
  String get checkedVehicleLabel => 'Vehicle';

  @override
  String get requestChangeAction => 'Request a change';

  @override
  String get requestChangeTitle => 'Request a change';

  @override
  String get requestChangeHint =>
      'Tell us what to change, for example your plate number or your ID.';

  @override
  String get requiredFieldMessage => 'Required';

  @override
  String get onbDocCommercialPermit => 'Commercial permit';

  @override
  String get docStatusValid => 'Valid';

  @override
  String get docStatusExpiringSoon => 'Expires soon';

  @override
  String get docStatusExpired => 'Expired';

  @override
  String get docStatusNoExpiry => 'No expiry date';

  @override
  String get docStatusMissing => 'Missing';

  @override
  String docExpiresOn(Object date) {
    return 'Expires on $date';
  }

  @override
  String get docUploadNew => 'Upload a new one';

  @override
  String get docAddExpiry => 'Add expiry date';

  @override
  String get docPickExpiryDone => 'Done';

  @override
  String get docRenewedMessage => 'Document sent. Our team has been told.';

  @override
  String get docExpirySavedMessage => 'Expiry date saved';

  @override
  String get docsIntro =>
      'Keep your documents valid so you can keep delivering. Upload a new one when it is renewed.';

  @override
  String get docIdentityNote =>
      'Your ID card was checked by our team. To change it, send a request.';

  @override
  String get notificationSettingsTitle => 'Notification settings';

  @override
  String get pushToggleTitle => 'Push notifications';

  @override
  String get pushToggleSubtitle =>
      'New deliveries, earnings, withdrawals and messages';

  @override
  String get pushStatusAllowed => 'Allowed on this phone';

  @override
  String get pushStatusBlocked => 'Blocked in your phone settings';

  @override
  String get pushStatusNotAsked => 'Your phone has not been asked yet';

  @override
  String get pushBlockedHint =>
      'Notifications are blocked for Naddina Rider on this phone. Turn them on in the phone settings to receive new deliveries.';

  @override
  String get pushOffWarning =>
      'While push is off you will not be told about new deliveries when the app is closed.';

  @override
  String get openPhoneSettingsAction => 'Open phone settings';

  @override
  String get onbContinue => 'Continue';

  @override
  String get onbFirstName => 'First Name';

  @override
  String get onbLastName => 'Last Name';

  @override
  String get onbCity => 'City';

  @override
  String get onbEmergencyTitle => 'Emergency Contact';

  @override
  String get onbContactName => 'Contact Name';

  @override
  String get onbRelationship => 'Relationship (e.g., Brother)';

  @override
  String get onbContactPhone => 'Contact Phone Number';

  @override
  String get onbNationalId => 'National ID Number';

  @override
  String get onbPlate => 'License Plate Number';

  @override
  String get onbColor => 'Vehicle Color';

  @override
  String get onbDocPhoto => 'Personal Photo';

  @override
  String get onbDocIdFront => 'ID card (front)';

  @override
  String get onbDocIdBack => 'ID card (back)';

  @override
  String get onbDocLicenseFront => 'Driving licence';

  @override
  String get onbDocLicenseBack => 'Driver\'s license back';

  @override
  String get onbDocRegistration => 'Vehicle Registration';

  @override
  String get onbDocInsurance => 'Vehicle Insurance';

  @override
  String get onbCreatePassword => 'Create Password';

  @override
  String get onbPasswordIntro =>
      'This password will be used to log into your driver account.';

  @override
  String get onbConfirmPassword => 'Confirm Password';

  @override
  String get onbPasswordMismatch => 'Passwords do not match';

  @override
  String get onbAgreeTerms => 'I agree to the Terms of Service';

  @override
  String get onbAgreePrivacy => 'I agree to the Privacy Policy';

  @override
  String get onbAgreeConduct => 'I agree to the Code of Conduct';

  @override
  String get onbAgreeStanding => 'I declare that I am in good standing';

  @override
  String get onbSubmit => 'Submit Registration';

  @override
  String get onbRejectedTitle => 'Application Rejected';

  @override
  String get onbRejectedIntro =>
      'Your application was not approved for the following reason:';

  @override
  String get onbSuspendedTitle => 'Account Suspended';

  @override
  String get onbSuspendedIntro =>
      'Your account has been suspended for the following reason:';

  @override
  String get onbDeactivatedTitle => 'Account Deactivated';

  @override
  String get onbDeactivatedIntro =>
      'Your account has been deactivated for the following reason:';

  @override
  String get onbContactSupport => 'Please contact support for details.';

  @override
  String get onbWaitingTitle => 'Your application is being reviewed';

  @override
  String get onbWaitingMessage =>
      'Our team is checking your details and documents. You will get a notification as soon as a decision is made.';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get notificationNewDeliveryTitle => 'New delivery available';

  @override
  String notificationNewDeliveryBody(String pickup, String distance) {
    return 'Restaurant $pickup • $distance km';
  }

  @override
  String get notificationEarningTitle => 'Earning added';

  @override
  String notificationEarningBody(String reference, String amount) {
    return 'Delivery #$reference • $amount';
  }

  @override
  String get notificationPaidTitle => 'Payment received';

  @override
  String notificationPaidBody(String amount) {
    return '$amount sent to your account';
  }

  @override
  String get notificationRejectedTitle => 'Withdrawal refused';

  @override
  String notificationRejectedBody(String reason) {
    return '$reason';
  }

  @override
  String get notificationDeliveryCancelledTitle => 'Delivery cancelled';

  @override
  String notificationDeliveryCancelledBody(String orderReference) {
    return 'The customer cancelled order $orderReference before pickup.';
  }

  @override
  String get deliveryCancelledMessage =>
      'The customer cancelled this delivery.';

  @override
  String get notificationDeliveryAssignedTitle => 'Delivery assigned to you';

  @override
  String notificationDeliveryAssignedBody(Object reference) {
    return 'Naddina assigned you order $reference.';
  }

  @override
  String get notificationSetOfflineTitle => 'You are offline';

  @override
  String get notificationSetOfflineBody => 'Open the app to receive orders.';

  @override
  String get notificationCodeUnlockedTitle => 'Delivery code unlocked';

  @override
  String notificationCodeUnlockedBody(Object reference) {
    return 'You can enter the delivery code for order $reference again.';
  }

  @override
  String get notificationUnknownTitle => 'Notification';

  @override
  String get timeAgoNow => 'Just now';

  @override
  String timeAgoMinutes(int count) {
    return '$count min ago';
  }

  @override
  String timeAgoHours(int count) {
    return '$count h ago';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '$count day ago',
    );
    return '$_temp0';
  }

  @override
  String get noNotifications => 'You\'re all caught up.';

  @override
  String get supportTitle => 'Support';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqSubtitle => 'Frequently asked questions';

  @override
  String get contactSupportTitle => 'Contact support';

  @override
  String get contactSupportSubtitle => 'We reply within 24h';

  @override
  String get issueDeliveryTitle => 'Delivery issue';

  @override
  String get issueDeliverySubtitle => 'Delay, error, etc.';

  @override
  String get issueCustomerTitle => 'Customer issue';

  @override
  String get issueCustomerSubtitle => 'The customer does not answer';

  @override
  String get issueRestaurantTitle => 'Restaurant issue';

  @override
  String get issueRestaurantSubtitle => 'Restaurant closed, etc.';

  @override
  String get accidentTitle => 'Accident / Emergency';

  @override
  String get accidentSubtitle => 'Immediate assistance needed';

  @override
  String get lostOrderTitle => 'Lost order';

  @override
  String get lostOrderSubtitle => 'No item received';

  @override
  String get reportIssueHint => 'Describe the problem';

  @override
  String get sendAction => 'Send';

  @override
  String get feedbackIssueTitle => 'Report an app problem';

  @override
  String get feedbackIssueSubtitle => 'Something does not work';

  @override
  String get feedbackIssueHint => 'Describe what went wrong';

  @override
  String get feedbackImprovementTitle => 'Suggest an improvement';

  @override
  String get feedbackImprovementSubtitle => 'An idea to make Naddina better';

  @override
  String get feedbackImprovementHint => 'Describe your idea';

  @override
  String get feedbackReviewTitle => 'Rate Naddina';

  @override
  String get feedbackReviewSubtitle => 'Tell us what you think of the app';

  @override
  String get feedbackReviewHint => 'Add a comment (optional)';

  @override
  String get feedbackSentMessage =>
      'Thank you. Your message reached the Naddina team.';

  @override
  String get reportSentMessage => 'Your message was sent to support.';

  @override
  String get supportPhoneUnavailable => 'The support number is not available.';

  @override
  String get faqQuestion1 => 'How do I receive a delivery?';

  @override
  String get faqAnswer1 =>
      'Go online from the home screen. As soon as a delivery near you is available, an offer appears: you have a few seconds to accept it.';

  @override
  String get faqQuestion2 => 'When will I be paid?';

  @override
  String get faqAnswer2 =>
      'Your earnings are added to your balance as soon as the delivery is completed. Request a withdrawal from the Earnings tab; the Naddina team then processes it.';

  @override
  String get faqQuestion3 => 'What are the delivery fees?';

  @override
  String get faqAnswer3 =>
      'The customer pays a delivery fee based on distance. Naddina keeps 150 XOF per delivery; the rest is yours.';

  @override
  String get faqQuestion4 => 'How do I contact support?';

  @override
  String get faqAnswer4 =>
      'Open Profile > Help and support, then call us or describe your problem.';

  @override
  String get emergencyTitle => 'Emergency';

  @override
  String get emergencyMessage =>
      'In case of an accident or immediate danger, contact us.';

  @override
  String get callNowAction => 'Call now';

  @override
  String get emergencyUnavailable =>
      'The emergency number is not configured yet.';

  @override
  String get viewAllAction => 'View all';

  @override
  String get resubmitFixApplicationAction => 'Fix and resubmit';

  @override
  String get resubmitScreenTitle => 'Fix your application';

  @override
  String get resubmitReasonTitle => 'Why it was rejected';

  @override
  String get resubmitIntro =>
      'Check your details, replace any missing or unclear document, then send your application again.';

  @override
  String get resubmitFinalDecisionNote =>
      'This decision is final and the application cannot be resubmitted. Contact support if you think this is a mistake.';

  @override
  String get resubmitSubmitAction => 'Resubmit application';

  @override
  String get resubmitDocumentUploaded => 'Uploaded';

  @override
  String get resubmitDocumentMissing => 'Missing, please upload';

  @override
  String get troubleTitle => 'Having trouble signing in?';

  @override
  String get troubleTipCode =>
      'Check that the number has 8 digits and is the one on your SIM card.';

  @override
  String get troubleTipWait =>
      'The code can take up to a minute. You can ask for a new one after the countdown.';

  @override
  String get troubleTipPassword =>
      'Forgot your password? Sign in with a code instead.';

  @override
  String get troubleContactTitle => 'Talk to us';

  @override
  String get callSupportAction => 'Call Naddina';

  @override
  String get whatsappSupportAction => 'Write on WhatsApp';

  @override
  String get emailSupportAction => 'Send an email';

  @override
  String get onbConsentsTitle => 'Agreements and consents';

  @override
  String get applicationTitle => 'Rider sign-up';

  @override
  String get applicationBasicSection => 'Basic information';

  @override
  String get applicationDocumentsSection => 'Documents to provide';

  @override
  String get applicationWorkType => 'Work type (optional)';

  @override
  String get workTypeFullTime => 'Full-time';

  @override
  String get workTypePartTime => 'Part-time';

  @override
  String get applicationDateOfBirth => 'Date of birth';

  @override
  String get applicationGender => 'Gender (optional)';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get documentHealthCertificate => 'Health certificate';

  @override
  String get documentToAdd => 'To add';

  @override
  String get documentOptional => 'Optional';

  @override
  String get errorDriverUnderAge =>
      'You must be at least 18 years old to become a rider.';

  @override
  String get reportProblemAction => 'Report a problem';

  @override
  String get problemMenuTitle => 'A problem?';

  @override
  String get problemCustomerUnreachable => 'Customer unreachable';

  @override
  String get problemWrongAddress => 'Wrong address';

  @override
  String get problemNoAccess => 'Cannot enter';

  @override
  String get problemDamagedOrder => 'Damaged order';

  @override
  String get problemCallFirst => 'Call the customer first';

  @override
  String get problemNoAccessHint => 'Closed gate, entry refused, etc.';

  @override
  String get problemDamagedOrderHint => 'Open packaging, spilled meal, etc.';

  @override
  String get notificationDetailTitle => 'Details';

  @override
  String get notificationFactDate => 'Date';

  @override
  String get notificationFactOrder => 'Order';

  @override
  String get notificationFactRestaurant => 'Restaurant';

  @override
  String get notificationFactDistance => 'Distance';

  @override
  String get notificationFactAmount => 'Amount';

  @override
  String get notificationFactReason => 'Reason';

  @override
  String get notificationOpenEarnings => 'See my earnings';

  @override
  String get notificationOpenDeliveries => 'See my deliveries';

  @override
  String get notificationOpenHome => 'Go to home';

  @override
  String get onbStepSubmitted => 'Application sent';

  @override
  String get onbStepReview => 'Checking your documents';

  @override
  String get onbStepDecision => 'Account activated';

  @override
  String get onbApprovedTitle => 'Application approved';

  @override
  String get onbApprovedMessage => 'Welcome! Sign in to start delivering.';

  @override
  String get onbCheckStatusAction => 'Refresh status';

  @override
  String get onbStillReviewing => 'Your application is still being reviewed.';

  @override
  String get onbReasonTitle => 'Reason';

  @override
  String get notificationApplicationApprovedTitle => 'Application approved';

  @override
  String get notificationApplicationApprovedBody =>
      'Welcome! You can start delivering.';

  @override
  String get notificationApplicationRejectedTitle => 'Application declined';
}
