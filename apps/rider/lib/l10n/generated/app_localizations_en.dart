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
  String get deliveryCodeLockedTitle => 'Delivery code locked';

  @override
  String get deliveryCodeLockedChatSupport => 'Chat with Amansi Support';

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
  String get logoutAction => 'Log out';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to log out?';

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
    return 'Amansi assigned you order $reference.';
  }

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
  String get feedbackImprovementSubtitle => 'An idea to make Amansi better';

  @override
  String get feedbackImprovementHint => 'Describe your idea';

  @override
  String get feedbackReviewTitle => 'Rate Amansi';

  @override
  String get feedbackReviewSubtitle => 'Tell us what you think of the app';

  @override
  String get feedbackReviewHint => 'Add a comment (optional)';

  @override
  String get feedbackSentMessage =>
      'Thank you. Your message reached the Amansi team.';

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
      'Your earnings are added to your balance as soon as the delivery is completed. Request a withdrawal from the Earnings tab; the Amansi team then processes it.';

  @override
  String get faqQuestion3 => 'What are the delivery fees?';

  @override
  String get faqAnswer3 =>
      'The customer pays a delivery fee based on distance. Amansi keeps 150 XOF per delivery; the rest is yours.';

  @override
  String get faqQuestion4 => 'How do I contact support?';

  @override
  String get faqAnswer4 =>
      'Open Profile > Help and support, then call us or describe your problem.';

  @override
  String get termsSection1 => '1. Acceptance of the terms';

  @override
  String get termsSection2 => '2. Safety rules';

  @override
  String get termsSection3 => '3. Driver responsibilities';

  @override
  String get termsSection4 => '4. Payments and commissions';

  @override
  String get termsSection5 => '5. Termination';

  @override
  String get termsBody1 =>
      'By using the Amansi Driver app you accept these terms.';

  @override
  String get termsBody2 =>
      'Follow traffic laws and safety rules on every delivery.';

  @override
  String get termsBody3 =>
      'You deliver complete orders on time and treat customers and restaurants with respect.';

  @override
  String get termsBody4 =>
      'Your earnings are the delivery fee minus the Amansi commission shown in the app.';

  @override
  String get termsBody5 =>
      'Amansi may suspend or close an account if the terms are not respected.';

  @override
  String get termsDraftNote => 'Draft text, pending approval.';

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
  String get resubmitPersonalSection => 'Personal information';

  @override
  String get resubmitEmergencySection => 'Emergency contact';

  @override
  String get resubmitVehicleSection => 'Vehicle and ID';

  @override
  String get resubmitDocumentsSection => 'Documents';

  @override
  String get resubmitFirstName => 'First name';

  @override
  String get resubmitLastName => 'Last name';

  @override
  String get resubmitProvince => 'Province';

  @override
  String get resubmitCity => 'City';

  @override
  String get resubmitContactName => 'Contact name';

  @override
  String get resubmitContactRelationship => 'Relationship (e.g. Brother)';

  @override
  String get resubmitContactPhone => 'Contact phone number';

  @override
  String get resubmitNationalId => 'National ID number';

  @override
  String get resubmitPlate => 'License plate number';

  @override
  String get resubmitColor => 'Vehicle color';

  @override
  String get resubmitVehicleBicycle => 'Bicycle';

  @override
  String get resubmitVehicleMotorcycle => 'Motorcycle';

  @override
  String get resubmitVehicleCar => 'Car';

  @override
  String get resubmitSubmitAction => 'Resubmit application';

  @override
  String get resubmitDocumentUploaded => 'Uploaded';

  @override
  String get resubmitDocumentMissing => 'Missing, please upload';

  @override
  String get resubmitDocumentReplace => 'Replace';

  @override
  String get resubmitDocumentUpload => 'Upload';

  @override
  String get resubmitDocProfilePhoto => 'Personal photo';

  @override
  String get resubmitDocIdFront => 'ID card, front';

  @override
  String get resubmitDocIdBack => 'ID card, back';

  @override
  String get resubmitDocLicenseFront => 'Driver\'s license, front';

  @override
  String get resubmitDocLicenseBack => 'Driver\'s license, back';

  @override
  String get resubmitDocVehicleRegistration => 'Vehicle registration';

  @override
  String get resubmitInReviewTitle => 'Application resubmitted';

  @override
  String get resubmitUploadFailed =>
      'The document could not be uploaded. Check your connection and try again.';
}
