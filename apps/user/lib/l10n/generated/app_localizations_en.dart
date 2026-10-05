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
  String get genderMr => 'Mr.';

  @override
  String get genderMrs => 'Mrs.';

  @override
  String get recipientGenderLabel => 'Title (optional)';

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
  String get createPasswordDescription =>
      'Add a password to log in faster next time.';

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
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordDescription =>
      'Enter your current password, then choose a new one.';

  @override
  String get currentPasswordHint => 'Current password';

  @override
  String get currentPasswordIncorrect => 'Your current password is incorrect';

  @override
  String get passwordSavedMessage => 'Password saved';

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
  String get searchAction => 'Search';

  @override
  String get searchRestaurantHint => 'Search for a restaurant';

  @override
  String get filterOpenNow => 'Open now';

  @override
  String get filterTopRated => 'Top rated';

  @override
  String get filterTableBooking => 'Table booking';

  @override
  String get tableBookingTag => 'Table booking';

  @override
  String get exploreBannerTag => 'TABLE BOOKING';

  @override
  String get exploreBannerTitle => 'Book a table';

  @override
  String get exploreBannerSubtitle => 'Dinner, birthday or a celebration';

  @override
  String get exploreBannerAction => 'See';

  @override
  String get noRestaurantsMatchMessage => 'No restaurant matches your search.';

  @override
  String get clearFiltersAction => 'Clear filters';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get noNearbyRestaurantsMessage => 'No restaurants nearby yet';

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
  String get myReviewsTitle => 'My reviews';

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get footprintTitle => 'Footprint';

  @override
  String get tipHistoryTitle => 'Tip history';

  @override
  String get recommendationsTitle => 'Recommendations';

  @override
  String get inviteTitle => 'Invite';

  @override
  String get openShopTitle => 'Open shop';

  @override
  String get joinRiderTitle => 'Join rider';

  @override
  String get partnerUpTitle => 'Partner up';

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
  String get menuEmptyMessage => 'This menu is empty for now.';

  @override
  String get uncategorizedGroupTitle => 'Other';

  @override
  String get requiredOptionLabel => 'Required';

  @override
  String get optionalOptionLabel => 'Optional';

  @override
  String get chooseOneLabel => 'Choose 1';

  @override
  String chooseExactlyLabel(int count) {
    return 'Choose $count';
  }

  @override
  String chooseBetweenLabel(int min, int max) {
    return 'Choose $min to $max';
  }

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
  String get favoriteAction => 'Add to favorites';

  @override
  String get chatAction => 'Chat with the restaurant';

  @override
  String get shareAction => 'Share';

  @override
  String get infoDetailsTitle => 'Details';

  @override
  String get infoPhoneLabel => 'Phone';

  @override
  String get infoCallAction => 'Call';

  @override
  String get infoDirectionsAction => 'Get directions';

  @override
  String get infoOpeningHoursTitle => 'Opening hours';

  @override
  String get infoTodayLabel => 'Today';

  @override
  String get infoClosedDayLabel => 'Closed';

  @override
  String get infoLocationTitle => 'Location';

  @override
  String get infoBookingsLabel => 'Table booking';

  @override
  String get infoBookingsAvailable => 'Available';

  @override
  String get couldNotOpenMessage => 'Couldn\'t open this on your device';

  @override
  String get viewCartAction => 'View cart';

  @override
  String get cartTitle => 'My cart';

  @override
  String get cartEmptyMessage => 'Your cart is empty';

  @override
  String get cartEmptyHint => 'Add dishes from a restaurant to see them here.';

  @override
  String get cartClearAction => 'Clear';

  @override
  String get cartClearTitle => 'Clear your cart?';

  @override
  String get cartClearMessage =>
      'All the dishes will be removed from your cart.';

  @override
  String get cartSubtotalLabel => 'Subtotal';

  @override
  String get checkoutAction => 'Order';

  @override
  String get cartLineUnavailable => 'No longer available';

  @override
  String get cartLinePriceChanged => 'The price has changed';

  @override
  String get cartFromRestaurant => 'From';

  @override
  String get cartSubmitTitle => 'Place order';

  @override
  String get cartAddDeliveryAddress => 'Add a delivery address';

  @override
  String get cartDeliverNow => 'Deliver now';

  @override
  String get cartDeliverNowHint => 'As soon as the restaurant has prepared it';

  @override
  String get cartRemoveLine => 'Remove';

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

  @override
  String get restaurantTabBook => 'Book';

  @override
  String get myBookingsTitle => 'My bookings';

  @override
  String get newBookingTitle => 'Book a table';

  @override
  String get bookingNotAcceptingMessage =>
      'This restaurant doesn\'t take table bookings yet.';

  @override
  String get bookingDateLabel => 'Date';

  @override
  String get bookingChooseDate => 'Choose a date';

  @override
  String get bookingDoneAction => 'Done';

  @override
  String get bookingGuestsLabel => 'Guests';

  @override
  String get bookingTimeLabel => 'Time';

  @override
  String get bookingPickDateFirst =>
      'Choose a date to see the available times.';

  @override
  String get bookingNoSlotsMessage => 'No tables are open on this day.';

  @override
  String get bookingOccasionLabel => 'Occasion';

  @override
  String get occasionDinner => 'Dinner';

  @override
  String get occasionLunch => 'Lunch';

  @override
  String get occasionBirthday => 'Birthday';

  @override
  String get occasionAnniversary => 'Anniversary';

  @override
  String get occasionBusiness => 'Business';

  @override
  String get occasionOther => 'Other';

  @override
  String get bookingNoteLabel => 'Special request';

  @override
  String get bookingNoteHint => 'A cake, a quiet table, an allergy…';

  @override
  String get bookingPhoneLabel => 'Contact phone';

  @override
  String get bookingPhoneHint => '70 00 00 00';

  @override
  String get bookingDishesTitle => 'Dishes in advance';

  @override
  String get bookingDishesHint =>
      'Optional. Tell the restaurant what you would like. Nothing is paid now.';

  @override
  String get bookingAddDishAction => 'Add a dish';

  @override
  String get bookingRemoveDishAction => 'Remove';

  @override
  String get bookingEstimatedTotal => 'Estimated total';

  @override
  String get bookingChooseDishAction => 'Choose';

  @override
  String get bookingSendAction => 'Send request';

  @override
  String get bookingSentMessage =>
      'Request sent. The restaurant will answer soon.';

  @override
  String get bookingStatusPending => 'Awaiting answer';

  @override
  String get bookingStatusAccepted => 'Accepted';

  @override
  String get bookingStatusDeclined => 'Declined';

  @override
  String get bookingStatusCancelled => 'Cancelled';

  @override
  String bookingReasonLabel(String reason) {
    return 'Reason: $reason';
  }

  @override
  String bookingGuestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests',
      one: '1 guest',
    );
    return '$_temp0';
  }

  @override
  String get bookingCancelAction => 'Cancel booking';

  @override
  String get bookingCancelShortAction => 'Cancel';

  @override
  String get bookingCancelTitle => 'Cancel this booking?';

  @override
  String get bookingCancelMessage =>
      'The restaurant will be told your table is no longer needed.';

  @override
  String get bookingKeepAction => 'Keep it';

  @override
  String get bookingErrorSlotFull =>
      'That time is full. Please choose another time.';

  @override
  String get bookingErrorClosed => 'The restaurant is closed at that time.';

  @override
  String get bookingErrorTooSoon =>
      'Bookings must be made a little earlier. Please choose a later time.';

  @override
  String get bookingErrorTooFar =>
      'That day is too far ahead. Please choose an earlier date.';

  @override
  String get bookingErrorPartySize =>
      'That number of guests can\'t be booked online.';

  @override
  String get bookingErrorNotAccepting =>
      'This restaurant doesn\'t take table bookings right now.';

  @override
  String get bookingErrorUnknownDish =>
      'One of the dishes is no longer on the menu.';

  @override
  String get bookingErrorInvalidOptions =>
      'One of the dishes has options that are no longer valid.';

  @override
  String get bookingErrorAlreadyBooked =>
      'You already have a booking here at that time.';

  @override
  String get bookingHeroTitle => 'Reserve a table';

  @override
  String get bookingHeroSubtitle =>
      'Choose a day, a time and your guests. The restaurant confirms your request.';

  @override
  String get bookingHeroAction => 'Book a table';

  @override
  String get bookingUpcomingTitle => 'Upcoming';

  @override
  String get bookingPastTitle => 'Past';

  @override
  String get bookingEditAction => 'Change';

  @override
  String get editBookingTitle => 'Change your booking';

  @override
  String get bookingEditNotice =>
      'Changing the day, time, guests or dishes sends your request back to the restaurant for confirmation.';

  @override
  String get bookingChangesSentMessage =>
      'Changes sent. The restaurant will confirm again.';

  @override
  String get bookingSaveChangesAction => 'Send changes';

  @override
  String get bookingWhenTitle => 'When';

  @override
  String get requiredLabel => 'Required';

  @override
  String get optionalLabel => 'Optional';

  @override
  String get bookingMissingDate => 'Choose a day to continue';

  @override
  String get bookingMissingTime => 'Choose a time to continue';

  @override
  String get bookingMissingPhone => 'Enter a contact phone to continue';

  @override
  String get bookingCancelReasonTitle => 'Why are you cancelling?';

  @override
  String get bookingCancelReasonHint => 'Tell the restaurant why';

  @override
  String get bookingReasonChangeOfPlans => 'Change of plans';

  @override
  String get bookingReasonFoundAnotherPlace => 'Found another place';

  @override
  String get bookingReasonSomethingCameUp => 'Something came up';

  @override
  String get bookingCancelledMessage => 'Booking cancelled';

  @override
  String get bookingDeleteAction => 'Delete';

  @override
  String get bookingDeleteTitle => 'Delete this booking?';

  @override
  String get bookingDeleteMessage =>
      'It will disappear from your list. The restaurant keeps its own record of it.';

  @override
  String get bookingDeletedMessage => 'Booking deleted';

  @override
  String bookingDishesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dishes',
      one: '1 dish',
    );
    return '$_temp0';
  }

  @override
  String get bookingErrorPassed => 'The time of this booking has passed.';

  @override
  String get checkoutDeliveryFeeLabel => 'Delivery fee';

  @override
  String get checkoutServiceFeeLabel => 'Service fee';

  @override
  String get checkoutTotalLabel => 'Total';

  @override
  String get checkoutNoteLabel => 'Note';

  @override
  String get checkoutNoteEmpty => 'Add a note';

  @override
  String get checkoutNoteTitle => 'Add a note';

  @override
  String get checkoutNoteDone => 'Done';

  @override
  String get checkoutNotePlaceholder =>
      'Contactless delivery, leave it at the door, call me when you arrive';

  @override
  String get checkoutNoteTagsTitle => 'Quick tags';

  @override
  String get checkoutNoteTagNoSpice => 'No spice';

  @override
  String get checkoutNoteTagLeaveAtDoor => 'Leave it at the door';

  @override
  String get checkoutNoteTagCallMe => 'Call me when you arrive';

  @override
  String get checkoutNoteTagNoCutlery => 'No cutlery needed';

  @override
  String get checkoutChooseAddress =>
      'Choose a delivery address to see the total';

  @override
  String get checkoutTotalChanged =>
      'The prices have changed. Please check the new total.';

  @override
  String get checkoutQuoteFailed => 'We could not calculate the total.';

  @override
  String get paymentTitle => 'Order';

  @override
  String get paymentOrderDetails => 'Order details';

  @override
  String paymentTimeLeft(String time) {
    return 'Time left to pay $time';
  }

  @override
  String get paymentMethodsTitle => 'Payment method';

  @override
  String get paymentMethodCard => 'Bank card';

  @override
  String get paymentMethodCardHint => 'Visa, Mastercard';

  @override
  String get paymentMethodOrangeMoney => 'Orange Money';

  @override
  String get paymentMethodMoovMoney => 'Moov Money';

  @override
  String get paymentConfirm => 'Confirm payment';

  @override
  String get paymentExpired =>
      'The time to pay is over and the order was cancelled.';

  @override
  String get paymentFailed =>
      'The payment did not go through. Please try again.';

  @override
  String get paymentUnavailable => 'Card payment is not available right now.';

  @override
  String get paymentSuccessTitle => 'Payment successful';

  @override
  String get paymentSuccessMessage =>
      'The restaurant has been notified of your order.';

  @override
  String get paymentPending =>
      'Your payment is being confirmed. This can take a few seconds.';

  @override
  String get paymentCardMerchantName => 'Amansi';

  @override
  String get paymentDoneAction => 'Done';

  @override
  String paymentMethodComingSoonMessage(String method) {
    return '$method is coming soon';
  }

  @override
  String get orderPreparingTitle => 'The restaurant is preparing your meal';

  @override
  String get orderViewDetailsAction => 'View order details';

  @override
  String get orderPreparingMoreRestaurants => 'Still hungry?';

  @override
  String get orderDetailsDeliveryAddress => 'Delivery address';

  @override
  String get orderDetailsAmounts => 'Amounts';

  @override
  String get orderDetailsNote => 'Note';

  @override
  String get ordersTabAll => 'All orders';

  @override
  String get ordersTabToReview => 'To review';

  @override
  String get ordersTabRefunds => 'Refunds';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersEmptyMessage => 'Place your first order and follow it here';

  @override
  String get ordersEmptyAction => 'Discover restaurants';

  @override
  String get ordersToReviewEmpty => 'No orders to review';

  @override
  String get ordersRefundsEmpty => 'No refunds';

  @override
  String get ordersLoadError => 'Could not load your orders';

  @override
  String get orderAgainAction => 'Order again';

  @override
  String get orderReorderPartial =>
      'Some items are no longer available and were not added';

  @override
  String get orderReorderUnavailable =>
      'None of the items in this order are available right now';

  @override
  String orderItemsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get stagePendingPayment => 'Payment pending';

  @override
  String get stageAwaitingRestaurant => 'Waiting for the restaurant';

  @override
  String get stagePreparing => 'The restaurant is preparing your order';

  @override
  String get stageFindingRider => 'Finding a rider';

  @override
  String get stageRiderToRestaurant => 'The rider is heading to the restaurant';

  @override
  String get stageRiderAtRestaurant => 'The rider is at the restaurant';

  @override
  String get stageRiderOnTheWay => 'The rider is on the way';

  @override
  String get stageRiderArrived => 'The rider has arrived';

  @override
  String get stageDelivered => 'Order delivered';

  @override
  String get stageRejected => 'Order declined by the restaurant';

  @override
  String get stageCancelled => 'Order cancelled';

  @override
  String get trackingEstimatedArrival => 'Estimated arrival';

  @override
  String get trackingNoEstimate =>
      'The estimate appears once a rider is assigned';

  @override
  String trackingDeliveredAt(String time) {
    return 'Delivered at $time';
  }

  @override
  String trackingDistanceFromRestaurant(String distance) {
    return '$distance from the restaurant';
  }

  @override
  String trackingDistanceFromYou(String distance) {
    return '$distance from you';
  }

  @override
  String trackingMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get trackingCallRestaurant => 'Call restaurant';

  @override
  String get trackingContactRider => 'Contact rider';

  @override
  String get trackingCallFailed => 'Could not start the call';

  @override
  String get trackingRefreshTooltip => 'Refresh';

  @override
  String get trackingDeliveryCodeTitle => 'Delivery code';

  @override
  String get trackingDeliveryCodeHint =>
      'Give this code to the rider when they reach you';

  @override
  String get trackingRiderTitle => 'Your rider';

  @override
  String trackingRiderVehicle(String vehicle, String plate) {
    return '$vehicle · $plate';
  }

  @override
  String get trackingDeliveryInfoTitle => 'Delivery details';

  @override
  String get trackingAddressLabel => 'Address';

  @override
  String get trackingRecipientLabel => 'Recipient';

  @override
  String get trackingReferenceLabel => 'Order number';

  @override
  String get trackingPlacedAtLabel => 'Order placed';

  @override
  String get trackingNoteLabel => 'Note';

  @override
  String trackingStatusReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get trackingLoadError => 'Could not load the order tracking';

  @override
  String activeOrderBannerSubtitleArrival(String from, String to) {
    return 'Arrival $from – $to';
  }

  @override
  String get statusInDelivery => 'Out for delivery';
}
