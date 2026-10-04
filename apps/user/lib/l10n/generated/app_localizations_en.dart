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
  String get selectDeliveryAddressAction => 'Select delivery address';

  @override
  String get locationPinnedLabel => 'Location pinned';

  @override
  String get useThisLocationAction => 'Use this location';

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

  @override
  String get searchRestaurantOrDishHint => 'Search for a restaurant or dish';

  @override
  String get searchComingSoonMessage => 'Search is coming soon';

  @override
  String get categoryComingSoonMessage => 'Browsing by category is coming soon';

  @override
  String get nearbyRestaurantsTitle => 'Nearby restaurants';

  @override
  String get noNearbyRestaurantsMessage => 'No restaurants nearby yet';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get allCategoriesEmptyMessage => 'No categories yet';

  @override
  String get ordersComingSoonTitle => 'Orders';

  @override
  String get ordersComingSoonMessage =>
      'Your orders will appear here once you place one';

  @override
  String get profileTitle => 'Profile';

  @override
  String get languageFeatureLabel => 'Language';

  @override
  String get languageScreenTitle => 'Language';

  @override
  String get frenchLanguageLabel => 'Français';

  @override
  String get englishLanguageLabel => 'English';

  @override
  String get myAccountTitle => 'My account';

  @override
  String get avatarFieldLabel => 'Avatar';

  @override
  String get phoneNumberFieldLabel => 'Phone number';

  @override
  String get nameFieldLabel => 'Name';

  @override
  String get nameFieldHint => 'Your name';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get emailFieldHint => 'you@example.com';

  @override
  String get changeAvatarAction => 'Change photo';

  @override
  String get deleteAccountAction => 'Delete account';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmContent =>
      'This permanently deletes your account. This cannot be undone.';

  @override
  String get logOutAction => 'Log out';

  @override
  String get logOutConfirmTitle => 'Log out?';

  @override
  String get logOutConfirmContent =>
      'You\'ll need to sign in again to place orders.';

  @override
  String get myFeaturesTitle => 'My features';

  @override
  String get myServicesTitle => 'My services';

  @override
  String get myFavoritesTitle => 'My favorites';

  @override
  String get recentlyViewedTitle => 'Recently viewed';

  @override
  String get myReviewsTitle => 'My reviews';

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get rewardsTitle => 'Rewards';

  @override
  String get cutleryPreferencesTitle => 'Cutlery preferences';

  @override
  String get helpFeedbackTitle => 'Help & feedback';

  @override
  String get customerSupportTitle => 'Customer support';

  @override
  String get featureComingSoonMessage => 'This feature is coming soon';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get clearCacheAction => 'Clear cache';

  @override
  String get cacheClearedMessage => 'Cache cleared';

  @override
  String get networkDiagnosticsTitle => 'Network diagnostics';

  @override
  String get privacyManagementTitle => 'Privacy management';

  @override
  String get personalInfoCollectionListTitle =>
      'Personal information collection list';

  @override
  String get thirdPartyDataSharingTitle => 'Third-party data sharing';

  @override
  String get generalSettingsTitle => 'General';

  @override
  String get rateUsTitle => 'Enjoying Amansi? Rate us';

  @override
  String get aboutAmansiTitle => 'About Amansi';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get privacyPolicyAction => 'Privacy Policy';

  @override
  String get privacyTitle => 'Privacy management';

  @override
  String get privacyPolicyPendingMessage =>
      'Our Privacy Policy is being finalized and will be available here soon.';

  @override
  String get personalInformationSectionTitle => 'Personal information';

  @override
  String get personalInfoReviewTitle => 'Review & manage my information';

  @override
  String get personalInfoReviewSubtitle =>
      'View and manage your personal information by category';

  @override
  String get personalInfoDownloadTitle => 'Download my information';

  @override
  String get systemManagementSectionTitle => 'System management';

  @override
  String get systemPermissionsTitle => 'System permissions';

  @override
  String get systemPermissionsSubtitle =>
      'Manage the system permissions you\'ve granted this app';

  @override
  String get recommendationManagementSectionTitle => 'Recommendations';

  @override
  String get personalizedContentTitle => 'Personalized content';

  @override
  String get personalizedContentSubtitle =>
      'Turning this off may make recommendations less relevant to you.';

  @override
  String get personalizedAdsTitle => 'Personalized ads';

  @override
  String get personalizedAdsSubtitle =>
      'Turning this off won\'t stop ads, but they may be less relevant to you.';

  @override
  String get privacyProtectionSectionTitle => 'Privacy protection';

  @override
  String get recordingProtectionTitle => 'Delivery recording protection';

  @override
  String get recordingProtectionSubtitle =>
      'Helps protect your rights during delivery.';

  @override
  String get privacyNoticesSectionTitle => 'Privacy notices';

  @override
  String get privacyPolicySummaryTitle => 'Privacy policy summary';

  @override
  String get appPermissionsExplainedTitle => 'App permissions explained';

  @override
  String get homeTabLabel => 'Home';

  @override
  String get exploreTabLabel => 'Explore';

  @override
  String get ordersTabLabel => 'Orders';

  @override
  String get profileTabLabel => 'Profile';

  @override
  String get profileSaveSuccessMessage => 'Profile updated';

  @override
  String get accountPasswordLabel => 'Account password';

  @override
  String get openStatusLabel => 'Open';

  @override
  String get closedStatusLabel => 'Closed';

  @override
  String closedOpensAtLabel(String time) {
    return 'Closed · opens at $time';
  }

  @override
  String get reasonBusinessNotActiveMessage =>
      'This restaurant isn\'t taking orders right now';

  @override
  String get reasonLocationClosedMessage => 'Closed';

  @override
  String get reasonLocationTemporarilyUnavailableMessage =>
      'Temporarily unavailable';

  @override
  String get reasonOutsideOpeningHoursMessage => 'Outside opening hours';

  @override
  String get reasonOutsideDeliveryAreaMessage => 'Outside delivery area';

  @override
  String get avatarUpdateFailedMessage =>
      'Couldn\'t update your photo. Please try a JPG, PNG, or WebP image.';

  @override
  String get cuisineCategoriesTitle => 'Cuisine';

  @override
  String get dietaryCategoriesTitle => 'Dietary';

  @override
  String get tagCategoriesTitle => 'Discover';

  @override
  String get menuEmptyMessage => 'This menu is empty for now.';

  @override
  String get uncategorizedGroupTitle => 'Other';

  @override
  String get requiredOptionLabel => 'Required';

  @override
  String get optionalOptionLabel => 'Optional';

  @override
  String chooseUpToLabel(int count) {
    return 'Choose up to $count';
  }

  @override
  String addToCartAction(String total) {
    return 'Add · $total';
  }

  @override
  String get switchRestaurantTitle => 'Start a new cart?';

  @override
  String get switchRestaurantMessage =>
      'Your cart has items from another restaurant. Adding this item will empty it.';

  @override
  String get switchRestaurantConfirm => 'Start new cart';

  @override
  String get addToCartUnavailableMessage =>
      'This restaurant can\'t take orders right now.';

  @override
  String priceDeltaLabel(String amount) {
    return '+$amount';
  }

  @override
  String get restaurantTabMenu => 'Menu';

  @override
  String get restaurantTabReviews => 'Reviews';

  @override
  String get restaurantTabInfo => 'Info';

  @override
  String get reviewsEmptyMessage => 'No reviews yet.';

  @override
  String get infoAddressLabel => 'Address';

  @override
  String get infoStatusLabel => 'Status';

  @override
  String get infoDistanceLabel => 'Distance';

  @override
  String get viewCartAction => 'View cart';

  @override
  String restaurantTabReviewsCount(int count) {
    return 'Reviews ($count)';
  }

  @override
  String reviewCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'No reviews',
    );
    return '$_temp0';
  }

  @override
  String get reviewFilterAll => 'All';

  @override
  String get reviewFilterRecent => 'Recent';

  @override
  String get reviewFilterPositive => 'Positive';

  @override
  String get reviewFilterNegative => 'Negative';

  @override
  String get recentReviewsTitle => 'Recent reviews';

  @override
  String get relativeToday => 'Today';

  @override
  String relativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String relativeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String relativeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String relativeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String get ratingStatCaption => 'Reviews';
}
