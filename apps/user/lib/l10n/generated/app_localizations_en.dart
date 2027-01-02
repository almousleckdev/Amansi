// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Naddina';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get accountBlocked =>
      'Your account has been blocked. Contact support.';

  @override
  String get accountDeleted =>
      'This account has been deleted. Contact support.';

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
  String get homeNoAddressLabel => 'No address';

  @override
  String get addAddressAction => 'Add address';

  @override
  String get deleteAddressConfirmTitle => 'Delete this address?';

  @override
  String get deleteAddressConfirmContent => 'This cannot be undone.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get tryAgainAction => 'Try again';

  @override
  String get selectDeliveryAddressAction => 'Select delivery address';

  @override
  String get locationPinnedLabel => 'Location pinned';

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
  String get deliverHereTitle => 'Deliver to this address?';

  @override
  String deliverHereMessage(String address) {
    return '$address\n\nYou will see the restaurants around this address.';
  }

  @override
  String get browseAroundMeTitle => 'Use your position?';

  @override
  String get browseAroundMeMessage =>
      'You will see the restaurants around you.';

  @override
  String get makeDefaultConfirmTitle => 'Set as default address?';

  @override
  String makeDefaultConfirmMessage(String address) {
    return '$address\n\nYour orders will be delivered there and you will see the restaurants around it.';
  }

  @override
  String get changeAddressConfirm => 'Confirm';

  @override
  String get addressInUseLabel => 'Delivering here';

  @override
  String get logInAgainAction => 'Log in again';

  @override
  String get authWelcomeTitle => 'Welcome to Naddina';

  @override
  String get phoneAutoCreateHint =>
      'An Naddina account will be created automatically if this number isn\'t already registered.';

  @override
  String get orContinueWith => 'Or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get setPasswordTitle => 'Create a password';

  @override
  String get createPasswordDescription =>
      'Add a password to log in faster next time.';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordDescription =>
      'Enter your current password, then choose a new one.';

  @override
  String get passwordSavedMessage => 'Password saved';

  @override
  String get linkPhoneTitle => 'Verify your number';

  @override
  String get linkPhoneDescription =>
      'Your number is used for your deliveries and protects your account. We\'ll send you a code by SMS.';

  @override
  String get categoryAllSubcategories => 'All';

  @override
  String get noRestaurantsInCategoryMessage =>
      'No restaurants in this category yet';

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
  String get addressMoreDetailsAction => 'Add building or instructions';

  @override
  String itemChooseFirst(String group) {
    return 'Choose: $group';
  }

  @override
  String get exploreRankingTitle => 'Top rated near you';

  @override
  String get exploreDiscoverTitle => 'Places to discover';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get noNearbyRestaurantsMessage => 'No restaurants here yet';

  @override
  String get allCategoriesEmptyMessage => 'No categories yet';

  @override
  String get languageFeatureLabel => 'Language';

  @override
  String get languageScreenTitle => 'Language';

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
  String get deleteAccountAction => 'Delete account';

  @override
  String get deleteAccountConfirmContent =>
      'This permanently erases your account and personal data: your name, phone number, addresses, messages, saved restaurants and photos. Your past orders stay in anonymous form for accounting. This cannot be undone.';

  @override
  String get deleteAccountBlockedActiveOrders =>
      'You can\'t delete your account while an order is still in progress. Wait until it is delivered or cancelled, then try again.';

  @override
  String get deleteAccountBlockedOpenBookings =>
      'You can\'t delete your account while a table booking is pending or accepted. Cancel it first, then try again.';

  @override
  String get errorPasswordConfirmationFailed =>
      'The password is incorrect. Your account was not deleted.';

  @override
  String get signInOrCreateAccount => 'Sign in or create an account';

  @override
  String get guestOrdersTitle => 'Your orders will appear here';

  @override
  String get guestOrdersMessage =>
      'Sign in to place orders, follow your deliveries and see your order history.';

  @override
  String get guestProfileTitle => 'Welcome to Naddina';

  @override
  String get guestLocationLabel => 'Choose your address';

  @override
  String get currentPositionLabel => 'Current location';

  @override
  String get searchingPositionLabel => 'Finding your location…';

  @override
  String get cartAddressFarAway =>
      'This address is far from where you are now. Check where you want your order delivered.';

  @override
  String get notificationSettingsTitle => 'Notifications';

  @override
  String get pushToggleSubtitle =>
      'Order updates, deliveries, offers and messages';

  @override
  String get pushStatusAllowed => 'Allowed on this phone';

  @override
  String get pushStatusBlocked => 'Blocked in your phone settings';

  @override
  String get pushStatusNotAsked => 'Your phone has not been asked yet';

  @override
  String get pushBlockedHint =>
      'Notifications are blocked for Naddina on this phone. Turn them on in the phone settings to receive them.';

  @override
  String get openPhoneSettingsAction => 'Open phone settings';

  @override
  String get callSupportAction => 'Call Naddina';

  @override
  String get whatsappSupportAction => 'Write on WhatsApp';

  @override
  String get emailSupportAction => 'Send an email';

  @override
  String get linkOpenFailedMessage => 'Could not open the link.';

  @override
  String get myFeaturesTitle => 'My features';

  @override
  String get myServicesTitle => 'My services';

  @override
  String get myReviewsTitle => 'My reviews';

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get myReviewsEmpty => 'You have not left any review yet';

  @override
  String get myReviewsEmptyMessage =>
      'Reviews you leave after a delivery or a visit show up here.';

  @override
  String get myReviewsRiderLabel => 'Rider';

  @override
  String get invoicesEmpty => 'No invoices yet';

  @override
  String get invoicesEmptyMessage =>
      'An invoice is available once an order has been delivered.';

  @override
  String get invoiceTitle => 'Invoice';

  @override
  String invoiceNumber(String reference) {
    return 'Invoice $reference';
  }

  @override
  String get invoiceItemsTitle => 'Items';

  @override
  String get invoiceShareAction => 'Share invoice';

  @override
  String invoiceDeliveredOn(String date) {
    return 'Delivered on $date';
  }

  @override
  String get invoiceDeliveredTo => 'Delivered to';

  @override
  String get footprintTitle => 'Footprint';

  @override
  String get footprintEmpty => 'No restaurants viewed yet';

  @override
  String get footprintEmptyMessage =>
      'Restaurants you open will appear here so you can find them again.';

  @override
  String footprintViewedAt(String date) {
    return 'Viewed $date';
  }

  @override
  String get footprintRemoveAction => 'Remove from footprint';

  @override
  String get footprintClearAction => 'Clear';

  @override
  String get footprintClearConfirmTitle => 'Clear your footprint?';

  @override
  String get footprintClearConfirmContent =>
      'This removes every restaurant from the list. It does not affect your orders.';

  @override
  String get tipHistoryTitle => 'Tip history';

  @override
  String get tipRiderAction => 'Tip your rider';

  @override
  String get tipSheetTitle => 'Tip your rider';

  @override
  String get tipSheetMessage =>
      '100% of your tip goes to the rider. You can tip up to 24 hours after delivery, and a tip cannot be refunded.';

  @override
  String get tipCustomAmountHint => 'Other amount (FCFA)';

  @override
  String get tipChooseAmount => 'Choose an amount';

  @override
  String tipPayAction(String amount) {
    return 'Tip $amount';
  }

  @override
  String tipAmountRange(String min, String max) {
    return 'Enter an amount between $min and $max';
  }

  @override
  String get tipThanks => 'Thank you! Your rider received the tip.';

  @override
  String tipGivenLabel(String amount) {
    return 'You tipped $amount';
  }

  @override
  String get tipHistoryEmpty => 'No tips yet';

  @override
  String get tipHistoryEmptyMessage =>
      'Tips you give to riders after a delivery appear here.';

  @override
  String get errorTipOrderNotDelivered =>
      'You can tip once the order has been delivered.';

  @override
  String get errorTipNoRider => 'This order had no rider to tip.';

  @override
  String get errorTipWindowClosed => 'The time to tip this order has passed.';

  @override
  String get errorTipAlreadyGiven => 'You already tipped this order.';

  @override
  String get errorTipAmountInvalid => 'This tip amount is not allowed.';

  @override
  String get recommendationsTitle => 'Recommendations';

  @override
  String get inviteTitle => 'Invite Friends';

  @override
  String get openShopTitle => 'Open shop';

  @override
  String get joinRiderTitle => 'Join rider';

  @override
  String get partnerUpTitle => 'Partner up';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotifications => 'No notification yet';

  @override
  String get notificationDetailTitle => 'Details';

  @override
  String get notificationFactDate => 'Date';

  @override
  String get notificationFactOrder => 'Order';

  @override
  String get notificationFactRestaurant => 'Restaurant';

  @override
  String get notificationFactReason => 'Reason';

  @override
  String get notificationFactCoupon => 'Code';

  @override
  String get notificationOpenOrder => 'View the order';

  @override
  String get notificationOpenInvitations => 'View my invitations';

  @override
  String get notificationUnknownTitle => 'Notification';

  @override
  String get notificationOrderAcceptedTitle => 'Order accepted';

  @override
  String notificationOrderAcceptedBody(Object restaurant, Object reference) {
    return '$restaurant accepted order $reference.';
  }

  @override
  String get notificationOrderRejectedTitle => 'Order refused';

  @override
  String notificationReasonBody(Object restaurant, Object reason) {
    return '$restaurant: $reason';
  }

  @override
  String get notificationOrderPreparingTitle => 'Your order is being prepared';

  @override
  String notificationOrderPreparingBody(Object restaurant, Object reference) {
    return '$restaurant started order $reference.';
  }

  @override
  String get notificationOrderReadyTitle => 'Your order is ready';

  @override
  String notificationOrderReadyBody(Object reference) {
    return 'Order $reference is waiting for a rider.';
  }

  @override
  String get notificationOrderDeliveredTitle => 'Order delivered';

  @override
  String notificationOrderDeliveredBody(Object reference) {
    return 'Order $reference was delivered. Enjoy your meal!';
  }

  @override
  String get notificationRiderAssignedTitle => 'A rider has your order';

  @override
  String notificationRiderAssignedBody(Object reference) {
    return 'A rider is on the way to pick up order $reference.';
  }

  @override
  String get notificationRiderAtRestaurantTitle =>
      'Your rider is at the restaurant';

  @override
  String notificationRiderAtRestaurantBody(String reference) {
    return 'Your rider has arrived at the restaurant for order $reference.';
  }

  @override
  String get notificationOrderPickedUpTitle => 'Your order is on its way';

  @override
  String notificationOrderPickedUpBody(Object reference) {
    return 'Your rider picked up order $reference.';
  }

  @override
  String get arrivalAlertTitle => 'Your order has arrived';

  @override
  String get arrivalAlertMessage =>
      'Your rider is waiting for you. Give them your delivery code.';

  @override
  String get notificationRiderArrivedTitle => 'Your order has arrived';

  @override
  String notificationRiderArrivedBody(Object reference) {
    return 'Give your rider the delivery code for order $reference.';
  }

  @override
  String get notificationOrderRefundedTitle => 'Refund sent';

  @override
  String notificationOrderRefundedBody(Object amount) {
    return '$amount was sent back to you.';
  }

  @override
  String get notificationOrderCancelledTitle =>
      'Order cancelled by the restaurant';

  @override
  String get notificationBookingAcceptedTitle => 'Table confirmed';

  @override
  String notificationBookingBody(Object restaurant, Object when) {
    return '$restaurant, $when';
  }

  @override
  String get notificationBookingDeclinedTitle => 'Table request declined';

  @override
  String get notificationBookingCancelledTitle =>
      'Booking cancelled by the restaurant';

  @override
  String get notificationBookingUnansweredTitle => 'Table request not answered';

  @override
  String notificationBookingUnansweredBody(String restaurant) {
    return '$restaurant did not answer in time. Try another time or restaurant.';
  }

  @override
  String get notificationBookingTomorrowTitle => 'Your table tomorrow';

  @override
  String get notificationOpenBooking => 'View the booking';

  @override
  String get myBookingsTitle => 'My bookings';

  @override
  String get myBookingsComing => 'Upcoming';

  @override
  String get myBookingsPast => 'Past';

  @override
  String get myBookingsEmptyTitle => 'No bookings yet';

  @override
  String get myBookingsEmptyMessage =>
      'Book a table from a restaurant\'s page.';

  @override
  String get bookingScreenTitle => 'My booking';

  @override
  String get bookingComingAction => 'I am coming';

  @override
  String get bookingComingConfirmed => 'You confirmed that you are coming.';

  @override
  String get bookingRemindersTitle => 'Booking reminders';

  @override
  String get bookingRemindersSubtitle =>
      'The day before, before your table, then to leave your review';

  @override
  String get notificationReviewReplyTitle =>
      'The restaurant replied to your review';

  @override
  String get notificationReviewReplyBody =>
      'Open the restaurant page to read it.';

  @override
  String get checkoutCouponLabel => 'Coupon or code';

  @override
  String get checkoutCouponEmpty => 'Add a code';

  @override
  String get checkoutCouponTitle => 'Coupon or promo code';

  @override
  String get checkoutCouponHint => 'Your code';

  @override
  String get checkoutCouponApply => 'Apply';

  @override
  String get checkoutCouponRemove => 'Order without a coupon';

  @override
  String get couponUnknown => 'This code does not exist.';

  @override
  String get couponNotActive => 'This code is not active.';

  @override
  String get couponNotYetValid => 'This code is not valid yet.';

  @override
  String get couponExpired => 'This code has expired.';

  @override
  String get couponMinimumOrder =>
      'Your order is below the minimum for this code.';

  @override
  String get couponUsageLimit => 'This code can no longer be used.';

  @override
  String get couponWrongRestaurant => 'This code is for another restaurant.';

  @override
  String get couponCannotCombine => 'Only one code can be used per order.';

  @override
  String get couponNoEffect => 'This code changes nothing on this order.';

  @override
  String get promotionFreeDelivery => 'Free delivery';

  @override
  String promotionPercentOffOrder(Object percent) {
    return '$percent% off your order';
  }

  @override
  String promotionAmountOffOrder(Object amount) {
    return '$amount off your order';
  }

  @override
  String promotionPercentOffDelivery(Object percent) {
    return '$percent% off delivery';
  }

  @override
  String promotionAmountOffDelivery(Object amount) {
    return '$amount off delivery';
  }

  @override
  String promotionPercentOffServiceFee(Object percent) {
    return '$percent% off the service fee';
  }

  @override
  String promotionAmountOffServiceFee(Object amount) {
    return '$amount off the service fee';
  }

  @override
  String promotionMinimumOrder(Object amount) {
    return 'From $amount of food';
  }

  @override
  String get promotionNewCustomers => 'For new customers';

  @override
  String viewCartOfRestaurant(Object restaurant) {
    return 'Cart · $restaurant';
  }

  @override
  String offerChipPercentOff(Object percent) {
    return '-$percent%';
  }

  @override
  String offerChipAmountOff(Object amount) {
    return '-$amount';
  }

  @override
  String get offerChipOneFree => 'Buy 1, get 1 free';

  @override
  String offerChipSetMenu(String price) {
    return 'Set menu at $price';
  }

  @override
  String get addSetMenuAction => 'Add the set menu';

  @override
  String get setMenuAddedMessage => 'The set menu is in your cart.';

  @override
  String get restaurantNewsTitle => 'Offers and new restaurants';

  @override
  String get restaurantNewsSubtitle =>
      'Near your address, three messages a week at most, never at night';

  @override
  String get notificationPromotionNearbyTitle => 'Offer near you';

  @override
  String notificationPromotionNearbyBody(String restaurant, String promotion) {
    return '$restaurant: $promotion';
  }

  @override
  String get notificationRestaurantOpenedTitle => 'New restaurant';

  @override
  String notificationRestaurantOpenedBody(String restaurant) {
    return '$restaurant delivers to you.';
  }

  @override
  String get notificationOpenRestaurant => 'See the restaurant';

  @override
  String offerChipCode(Object code) {
    return 'Code $code';
  }

  @override
  String get filterPromotions => 'Promotions';

  @override
  String get filterFreeDelivery => 'Free delivery';

  @override
  String get couponUseAction => 'Use';

  @override
  String couponAppliedMessage(Object code) {
    return 'Code $code will be applied to your order.';
  }

  @override
  String get restaurantCouponsTitle => 'Promo codes';

  @override
  String get exploreCouponTag => 'PROMO CODE';

  @override
  String exploreCouponTitle(Object code) {
    return 'Use code $code';
  }

  @override
  String get myCouponsTitle => 'My coupons';

  @override
  String get couponsToUse => 'To use';

  @override
  String get couponsUsed => 'Used';

  @override
  String get couponsEnded => 'Expired';

  @override
  String get couponsEmpty => 'No coupon here';

  @override
  String get couponsEmptyMessage =>
      'When Naddina gives you a coupon, it arrives here.';

  @override
  String get couponWelcomeBack => 'Good to see you again';

  @override
  String get couponFromNaddina => 'A gift from Naddina';

  @override
  String get couponFromReferral => 'Invitation reward';

  @override
  String get couponAllRestaurants => 'all restaurants';

  @override
  String get couponUsed => 'Used';

  @override
  String get couponEndsSoon => 'Ends soon';

  @override
  String couponEndedOn(Object date) {
    return 'Expired on $date';
  }

  @override
  String couponEndsToday(Object time) {
    return 'Expires today at $time';
  }

  @override
  String couponDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String couponReceivedTitle(Object title) {
    return '$title, a gift for you';
  }

  @override
  String get couponReceivedMessage =>
      'Already added to your coupons. It applies by itself at checkout.';

  @override
  String get couponChooseMeal => 'Choose a meal';

  @override
  String get couponHaveCode => 'Do you have a code?';

  @override
  String get couponBestIsChosen => 'The best coupon is chosen for you';

  @override
  String get couponBestCanChange => 'You can change it before you pay';

  @override
  String get checkoutAvailableCodes => 'Codes available for this restaurant';

  @override
  String checkoutCouponLine(Object code) {
    return 'Code $code';
  }

  @override
  String couponRejectedLine(Object code, Object reason) {
    return '$code: $reason';
  }

  @override
  String get couponStillPromotion =>
      'The restaurant\'s promotion still applies.';

  @override
  String checkoutDeliveryFeeAt(Object distance) {
    return 'Delivery ($distance by road)';
  }

  @override
  String get newTag => 'New';

  @override
  String get seeAllAction => 'See all';

  @override
  String promotionOnWholeMenu(Object amount) {
    return '$amount on the whole menu';
  }

  @override
  String promotionOnSomeDishes(Object amount) {
    return '$amount on some dishes';
  }

  @override
  String promotionHours(Object from, Object until) {
    return 'from $from to $until';
  }

  @override
  String get promotionsNearbyTitle => 'Deals near you';

  @override
  String get promotionsOpenNow => 'Open now';

  @override
  String get lowPricesTitle => 'Low prices';

  @override
  String lowPricesUpTo(Object amount) {
    return 'Up to $amount';
  }

  @override
  String campaignRestaurantsCelebrate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restaurants celebrate with you',
      one: '1 restaurant celebrates with you',
    );
    return '$_temp0';
  }

  @override
  String campaignRestaurantCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restaurants',
      one: '1 restaurant',
    );
    return '$_temp0';
  }

  @override
  String get campaignDishesTitle => 'Festive dishes';

  @override
  String get campaignMenusTitle => 'Whole menu on offer';

  @override
  String get campaignWholeMenuNoMinimum => 'No minimum order';

  @override
  String get campaignBookTitle => 'Celebrate at the restaurant';

  @override
  String get campaignBookBody => 'Book a table near you';

  @override
  String get newRestaurantsTitle => 'New restaurants';

  @override
  String get newRestaurantsIntro => 'They just arrived near you';

  @override
  String get newRestaurantsEmpty => 'No new restaurant near you right now';

  @override
  String newRestaurantLikedCategory(Object category) {
    return 'You like: $category';
  }

  @override
  String get newRestaurantVeryClose => 'Very close to you';

  @override
  String get newRestaurantDelivers => 'Delivers to your address';

  @override
  String onNaddinaSince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'On Naddina for $days days',
      one: 'On Naddina for 1 day',
      zero: 'On Naddina since today',
    );
    return '$_temp0';
  }

  @override
  String get menuPromotedSection => 'On offer';

  @override
  String cartSavings(Object amount) {
    return 'You save $amount';
  }

  @override
  String campaignUntil(Object date) {
    return 'Until $date';
  }

  @override
  String offerEnds(Object date) {
    return 'until $date';
  }

  @override
  String restaurantMinOrder(Object amount) {
    return 'Min $amount';
  }

  @override
  String restaurantDeliveryEstimate(Object amount) {
    return 'Delivery ~$amount';
  }

  @override
  String get helpFeedbackTitle => 'Help & feedback';

  @override
  String get customerSupportTitle => 'Customer support';

  @override
  String get supportIntro =>
      'Tell us what happened and we will help. Chat is the fastest way to reach the team.';

  @override
  String get supportChatRow => 'Chat with Naddina';

  @override
  String get supportChatRowHint => 'Write to the support team in the app';

  @override
  String get supportHelpCenterRow => 'Help centre';

  @override
  String get supportHelpCenterRowHint =>
      'Answers to common questions on our website';

  @override
  String get supportFeedbackRowHint =>
      'Report a problem or suggest an improvement';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get clearCacheAction => 'Clear cache';

  @override
  String get cacheClearedMessage => 'Cache cleared';

  @override
  String get networkDiagnosticsTitle => 'Network diagnostics';

  @override
  String get termsOfUseTitle => 'Terms of use';

  @override
  String get cookiesPolicyTitle => 'Cookies policy';

  @override
  String get personalInfoDownloadSubtitle =>
      'Ask the Naddina team for a copy of your data';

  @override
  String get dataCopyRequestSubject => 'Request for a copy of my data';

  @override
  String get dataCopyRequestBody =>
      'Hello Naddina team,\n\nI would like to receive a copy of the personal data you hold about me. Please confirm how you will verify my identity.\n\nThank you.';

  @override
  String get diagnosticsAllGood => 'Everything is working';

  @override
  String get diagnosticsProblemFound => 'We could not reach Naddina';

  @override
  String get diagnosticsServerRow => 'Naddina servers';

  @override
  String get diagnosticsServerUnreachable => 'Unreachable';

  @override
  String get diagnosticsNotificationsRow => 'Notifications';

  @override
  String get diagnosticsLocationRow => 'Location';

  @override
  String get diagnosticsRunAgain => 'Run the check again';

  @override
  String diagnosticsServerReachable(int milliseconds) {
    return 'Reachable · $milliseconds ms';
  }

  @override
  String get privacyManagementTitle => 'Privacy management';

  @override
  String get rateUsTitle => 'Enjoying Naddina? Rate us';

  @override
  String get aboutAmansiTitle => 'About Naddina';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get privacyPolicyAction => 'Privacy Policy';

  @override
  String get privacyTitle => 'Privacy management';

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
  String get privacyNoticesSectionTitle => 'Privacy notices';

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
  String reasonBelowMinimumOrderMessage(String amount) {
    return 'The minimum order is $amount. Add more to your cart to continue.';
  }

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
  String get moreFromVendorHeading => 'More from this vendor';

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
  String get chatListAction => 'Messages';

  @override
  String get trackingChatInApp => 'Chat in the app';

  @override
  String get chatUnavailableMessage => 'This chat is not available right now.';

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
  String get ratingStatCaption => 'Reviews';

  @override
  String get restaurantTabBook => 'Book';

  @override
  String get bookingNoSlotsMessage => 'No tables are open on this day.';

  @override
  String get bookingOccasionLabel => 'An occasion?';

  @override
  String get bookingNoteLabel => 'A word for the restaurant';

  @override
  String get bookingNoteHint => 'A cake, a quiet table, an allergy…';

  @override
  String get bookingPhoneLabel => 'Contact phone';

  @override
  String get bookingPhoneHint => '70 00 00 00';

  @override
  String get bookingDishesTitle => 'Dishes ordered in advance';

  @override
  String get bookingDishesHint =>
      'Ready when you arrive, paid at the restaurant';

  @override
  String get bookingAddDishAction => 'Add';

  @override
  String get bookingRemoveDishAction => 'Remove';

  @override
  String get bookingSendAction => 'Send request';

  @override
  String get bookingSentMessage =>
      'Request sent. The restaurant will answer soon.';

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
  String bookingTimeUnavailableForGuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests',
      one: '1 guest',
    );
    return 'That time is not open for $_temp0. Please choose another time.';
  }

  @override
  String get bookingCheckingAvailability =>
      'Checking that time for your guests…';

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
  String get requiredLabel => 'Required';

  @override
  String get optionalLabel => 'Optional';

  @override
  String get bookingMissingTime => 'Choose a time to continue';

  @override
  String get bookingMissingPhone => 'Enter a contact phone to continue';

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
  String get paymentCardMerchantName => 'Naddina';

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
  String get errorOrderNotRemovable =>
      'An order that is still in progress cannot be removed.';

  @override
  String get ordersSwipeDetails => 'Details';

  @override
  String get ordersSwipeDelete => 'Delete';

  @override
  String get orderRemoveTitle => 'Remove this order?';

  @override
  String get orderRemoveMessage =>
      'It disappears from your orders list. Your invoices keep it.';

  @override
  String get orderRemoveAction => 'Remove';

  @override
  String get orderRemovedMessage => 'Order removed';

  @override
  String get orderDetailsItems => 'Items';

  @override
  String get orderDetailsTimeline => 'Progress';

  @override
  String get orderDetailsRestaurant => 'Restaurant';

  @override
  String get orderDetailsPlaced => 'Placed';

  @override
  String get orderDetailsPaid => 'Paid';

  @override
  String get orderDetailsAccepted => 'Accepted';

  @override
  String get orderDetailsPreparing => 'Preparing';

  @override
  String get orderDetailsReady => 'Ready for pickup';

  @override
  String get orderDetailsDelivered => 'Delivered';

  @override
  String get orderDetailsRejected => 'Rejected';

  @override
  String get orderDetailsCancelled => 'Cancelled';

  @override
  String orderDetailsQuantityPrice(int quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get reviewAddPhoto => 'Add a photo';

  @override
  String get reviewPhotosHint =>
      'Up to 4 photos. Swipe a photo to the left to remove it.';

  @override
  String reviewPhotoLabel(int number) {
    return 'Photo $number';
  }

  @override
  String get reviewPhotoRemove => 'Remove';

  @override
  String get reviewPhotosTitle => 'Photos';

  @override
  String get orderDetailsNote => 'Note';

  @override
  String get ordersTabAll => 'All';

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
  String get ordersToReviewEmpty => 'Nothing to review for now';

  @override
  String get ordersRefundsEmpty => 'No refunds';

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
      'The estimate appears once the restaurant accepts your order';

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
  String get trackingRiderPositionStale =>
      'The rider\'s position is not updating at the moment.';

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
  String activeOrderBannerSubtitleArrival(String from, String to) {
    return 'Arrival $from – $to';
  }

  @override
  String get statusInDelivery => 'Out for delivery';

  @override
  String get bannerStagePendingPayment => 'Payment pending';

  @override
  String get bannerStageAwaitingRestaurant => 'Waiting for the restaurant';

  @override
  String get bannerStagePreparing => 'Order preparing';

  @override
  String get bannerStageFindingRider => 'Finding a rider';

  @override
  String get bannerStageRiderEnRoute => 'Rider on the way';

  @override
  String get bannerStageRiderAtRestaurant => 'Rider at the restaurant';

  @override
  String get bannerStageDelivering => 'Delivery in progress';

  @override
  String get bannerStageRiderArrived => 'Rider has arrived';

  @override
  String get bannerStageDelivered => 'Order delivered';

  @override
  String get bannerStageRejected => 'Order declined';

  @override
  String get bannerStageCancelled => 'Order cancelled';

  @override
  String get trackingEditAddress => 'Edit address';

  @override
  String get trackingExpedite => 'Speed up';

  @override
  String get trackingChatRider => 'Message rider';

  @override
  String get trackingCallRider => 'Call the rider';

  @override
  String get trackingExpediteSent => 'The restaurant knows you are in a hurry';

  @override
  String get trackingEditAddressTitle => 'Edit delivery details';

  @override
  String get trackingEditAddressHint =>
      'The pin on the map stays the same. Change the details the rider needs to find you.';

  @override
  String get trackingEditLandmark => 'Landmark';

  @override
  String get trackingEditStreet => 'Street';

  @override
  String get trackingEditNeighborhood => 'Neighborhood';

  @override
  String get trackingEditCity => 'City';

  @override
  String get trackingEditBuilding => 'Building details';

  @override
  String get trackingEditNote => 'Delivery note';

  @override
  String get trackingEditRecipientName => 'Recipient name';

  @override
  String get trackingEditRecipientPhone => 'Recipient phone';

  @override
  String get trackingEditSave => 'Save';

  @override
  String get trackingEditSaved => 'Delivery details updated';

  @override
  String get otherReasonLabel => 'Another reason';

  @override
  String get trackingCancelOrder => 'Cancel order';

  @override
  String get trackingCancelTitle => 'Cancel this order?';

  @override
  String get trackingCancelMessage =>
      'You will be refunded in full. You cannot cancel once the rider has picked up your order.';

  @override
  String get trackingCancelConfirm => 'Yes, cancel';

  @override
  String get trackingKeepOrder => 'Keep my order';

  @override
  String get orderCancelReasonHint => 'Write your reason';

  @override
  String get orderReasonChangedMind => 'Changed my mind';

  @override
  String get orderReasonOrderedByMistake => 'Ordered by mistake';

  @override
  String get orderReasonWrongAddress => 'Wrong delivery address';

  @override
  String get orderReasonTooLong => 'Taking too long';

  @override
  String get trackingCancelDone =>
      'Order cancelled. Your refund is on its way.';

  @override
  String get errorOrderAlreadyPickedUp =>
      'The rider already picked up this order';

  @override
  String get errorOrderDetailsLocked =>
      'The delivery details can no longer be changed';

  @override
  String get errorOrderNotBeingPrepared =>
      'The restaurant is not preparing this order';

  @override
  String get reviewAction => 'Leave a review';

  @override
  String get reviewedLabel => 'Reviewed';

  @override
  String get reviewTitle => 'Rate your order';

  @override
  String get reviewRestaurantLabel => 'Restaurant';

  @override
  String get reviewDriverLabel => 'Rider';

  @override
  String get reviewCommentHint => 'Tell us more (optional)';

  @override
  String get reviewSubmit => 'Submit review';

  @override
  String get reviewThanks => 'Thank you for your review';

  @override
  String get reviewAlready => 'You already reviewed this order';

  @override
  String get reviewNotAvailable => 'Only a delivered order can be reviewed';

  @override
  String get refundStatusPending => 'Refund on its way';

  @override
  String get refundStatusRefunded => 'Refunded';

  @override
  String get refundStatusProcessing => 'Refund being processed';

  @override
  String refundAmountLabel(String amount) {
    return 'Refund amount: $amount';
  }

  @override
  String get wishlistTitle => 'Wishlist';

  @override
  String get wishlistEmpty => 'No saved restaurants yet';

  @override
  String get wishlistEmptyMessage =>
      'Tap the heart on a restaurant to save it here.';

  @override
  String get wishlistAdded => 'Saved to your wishlist';

  @override
  String get wishlistRemoved => 'Removed from your wishlist';

  @override
  String get wishlistUnavailable => 'Not available right now';

  @override
  String get wishlistRemoveAction => 'Remove from wishlist';

  @override
  String get wishlistAddAction => 'Add to wishlist';

  @override
  String get errorWishlistFull =>
      'Your wishlist is full. Remove a restaurant before adding another.';

  @override
  String get chatNoOrderMessage =>
      'Place an order or book a table to chat with this restaurant.';

  @override
  String get inviteLockedTitle => 'Invite friends after your first order';

  @override
  String get inviteLockedMessage =>
      'Once your first order is delivered you can generate a QR code to invite friends and earn discounts.';

  @override
  String get inviteGenerateAction => 'Generate invitation';

  @override
  String get inviteGenerateMessage =>
      'Create a QR code your friends can scan to join Naddina.';

  @override
  String get inviteQrTitle => 'Scan to join Naddina';

  @override
  String get inviteQrSubtitle => 'Open the Naddina app and scan this code';

  @override
  String inviteExpiresIn(Object time) {
    return 'Expires in $time';
  }

  @override
  String get inviteExpired => 'Expired';

  @override
  String inviteTimeDays(int days, int hours) {
    return '${days}d ${hours}h';
  }

  @override
  String inviteTimeHours(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String inviteTimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String inviteSlotsUsed(int used, int max) {
    return '$used of $max friends joined';
  }

  @override
  String inviteSlotsRemaining(int count) {
    return '$count spots left';
  }

  @override
  String get inviteShareAction => 'Share invitation';

  @override
  String inviteShareText(Object link) {
    return 'Join me on Naddina and get a discount on your first order! $link';
  }

  @override
  String get inviteShareFileName => 'amansi-invitation.png';

  @override
  String inviteNextAt(Object date) {
    return 'You can create a new invitation on $date';
  }

  @override
  String inviteYouEarn(Object reward) {
    return 'You earn: $reward';
  }

  @override
  String inviteFriendEarns(Object reward) {
    return 'Your friend earns: $reward';
  }

  @override
  String get inviteRewardWhen =>
      'Rewards are given after a friend\'s first order is delivered.';

  @override
  String get inviteRewardsTitle => 'Rewards earned';

  @override
  String get inviteRewardsEmpty =>
      'Rewards you earn appear here after a friend\'s first order.';

  @override
  String get inviteHistoryTitle => 'Your friends';

  @override
  String get inviteHistoryEmpty => 'No friend has joined yet.';

  @override
  String get inviteFriendFallback => 'A friend';

  @override
  String get inviteStatusPending => 'Waiting for their first order';

  @override
  String get inviteStatusRegistered => 'First order in progress';

  @override
  String get inviteStatusQualified => 'First order delivered';

  @override
  String get inviteStatusRewarded => 'Reward earned';

  @override
  String get inviteStatusRejected => 'Not eligible';

  @override
  String get inviteStatusExpired => 'Expired';

  @override
  String get rewardAvailable => 'Available';

  @override
  String get rewardUsed => 'Used';

  @override
  String get rewardExpired => 'Expired';

  @override
  String rewardValidUntil(Object date) {
    return 'Valid until $date';
  }

  @override
  String get rewardUseAtCheckout => 'Enter this code at checkout';

  @override
  String get rewardCopyCode => 'Copy code';

  @override
  String get rewardCodeCopied => 'Code copied';

  @override
  String rewardFixedOff(Object amount) {
    return '$amount off';
  }

  @override
  String rewardPercentOff(Object percent) {
    return '$percent% off';
  }

  @override
  String rewardUpTo(Object amount) {
    return 'up to $amount';
  }

  @override
  String rewardMinimumOrder(Object amount) {
    return 'on orders of $amount or more';
  }

  @override
  String rewardValidDays(int days) {
    return 'valid for $days days';
  }

  @override
  String get rewardAsInviter => 'For inviting a friend';

  @override
  String get rewardAsInvitee => 'Welcome gift';

  @override
  String inviteReferredByTitle(Object name) {
    return 'You joined through $name';
  }

  @override
  String inviteReferredByPending(Object reward) {
    return 'Get your first order delivered to earn your reward: $reward.';
  }

  @override
  String get inviteReferredByPendingNoReward =>
      'Get your first order delivered to complete your invitation.';

  @override
  String get inviteReferredByRewarded =>
      'Your reward is ready. Find it in Rewards earned.';

  @override
  String get scanHint => 'QR code of a table or a friend';

  @override
  String get scanEnterCodeAction => 'Enter an invitation code';

  @override
  String get scanCameraUnavailable =>
      'The camera is not available. You can enter the code instead.';

  @override
  String get scanCameraDenied =>
      'Camera access is needed to scan a code. You can allow it in settings or enter the code instead.';

  @override
  String get enterCodeTitle => 'Enter invitation code';

  @override
  String get enterCodeHint => 'Paste the code or link';

  @override
  String get enterCodeAction => 'Join';

  @override
  String get attachSuccessTitle => 'You joined the invitation';

  @override
  String attachSuccessFrom(Object name) {
    return '$name invited you to Naddina.';
  }

  @override
  String attachSuccessReward(Object reward) {
    return 'Get your first order delivered to earn $reward.';
  }

  @override
  String get attachSuccessNoReward =>
      'Get your first order delivered to complete your invitation.';

  @override
  String get attachInvalidCode =>
      'This is not a Naddina table or invitation code.';

  @override
  String get errorReferralNotUnlocked =>
      'Get your first order delivered to invite friends.';

  @override
  String get errorReferralCooldown => 'You can create a new invitation later.';

  @override
  String get errorReferralInvalidCode => 'This invitation code is not valid.';

  @override
  String get errorReferralExpired => 'This invitation has expired.';

  @override
  String get errorReferralRevoked => 'This invitation is no longer valid.';

  @override
  String get errorReferralFull =>
      'This invitation has already reached its maximum number of friends.';

  @override
  String get errorReferralAlreadyReferred =>
      'You have already joined through an invitation.';

  @override
  String get errorReferralOwnInvitation =>
      'You cannot use your own invitation.';

  @override
  String get errorReferralNotNewCustomer =>
      'Invitations are only for customers who have not ordered yet.';

  @override
  String get errorReferralInviterUnavailable =>
      'This invitation is no longer valid.';

  @override
  String get scanQrAction => 'Scan an invitation';

  @override
  String get notificationReferralUnlockedTitle => 'Invite your friends';

  @override
  String get notificationReferralUnlockedBody =>
      'Your first order is delivered. You can now invite friends and earn discounts.';

  @override
  String get notificationReferralJoinedTitle => 'A friend joined';

  @override
  String get notificationReferralJoinedBody =>
      'A friend used your invitation. Your reward comes after their first delivered order.';

  @override
  String get notificationReferralRewardedTitle => 'Discount earned';

  @override
  String get notificationReferralRewardedBody =>
      'You earned a discount through an invitation. Find it in Rewards earned.';

  @override
  String get attachDoneAction => 'Done';

  @override
  String get loadMoreAction => 'Load more';

  @override
  String get inviteDownloadAction => 'Download QR code';

  @override
  String get inviteDownloadDone => 'QR code saved to your photos.';

  @override
  String get inviteDownloadFailed =>
      'Could not save the QR code. Allow photo access and try again.';

  @override
  String get firstPasswordDescription =>
      'Last step: choose a password so you can also log in with your phone number.';

  @override
  String get googleSignInFailed =>
      'Google sign-in isn\'t available right now. Use your phone number instead.';

  @override
  String get appleSignInFailed =>
      'Apple sign-in isn\'t available right now. Use your phone number instead.';

  @override
  String get errorSocialAccountAlreadyLinked =>
      'This number is already linked to another Google or Apple account. Log in with your phone number.';

  @override
  String get errorPhoneAlreadyUsed =>
      'This number already belongs to another account.';

  @override
  String get noNearbyRestaurantsHint =>
      'Try another address, or register your restaurant.';

  @override
  String get changeDeliveryAddressAction => 'Change address';

  @override
  String get chooseOptionsAction => 'Choose';

  @override
  String get restaurantReviewsTitle => 'Restaurant reviews';

  @override
  String get seeAllReviewsAction => 'See all';

  @override
  String chosenOptionsLabel(String options) {
    return 'Chosen: $options';
  }

  @override
  String get closeAction => 'Close';

  @override
  String get notificationOrderNoAnswerTitle => 'Order cancelled';

  @override
  String notificationOrderNoAnswerBody(String restaurant, String reference) {
    return '$restaurant did not answer order $reference. You will be refunded.';
  }

  @override
  String get notificationRiderChangedTitle => 'Rider change';

  @override
  String notificationRiderChangedBody(String reference) {
    return 'We are looking for another rider for order $reference.';
  }

  @override
  String get notificationAccountBlockedTitle => 'Account blocked';

  @override
  String get notificationAccountUnblockedTitle => 'Account unblocked';

  @override
  String get notificationAccountUnblockedBody => 'You can order again.';

  @override
  String get errorOrderAlreadyPlaced =>
      'Your order is already recorded. Find it in your orders.';

  @override
  String get bookingTableTitle => 'Book a table';

  @override
  String bookingBookAction(String moment) {
    return 'Book $moment';
  }

  @override
  String get bookingPromise =>
      'The restaurant answers in the app. Free, and you can cancel until the time.';

  @override
  String get bookingOthersTitle => 'Your other bookings';

  @override
  String get bookingMessageAction => 'Message';

  @override
  String get bookingSeeAction => 'See my booking';

  @override
  String get bookingFormTitle => 'Your booking';

  @override
  String get bookingChangeAction => 'Change';

  @override
  String get bookingChooseDishesTitle => 'Choose dishes';

  @override
  String get bookingSearchDish => 'Search for a dish';

  @override
  String get bookingChoiceToMake => 'Choice to make';

  @override
  String get bookingAddDishesAction => 'Add to the booking';

  @override
  String get bookingTableChangedTitle => 'Your table has changed';

  @override
  String bookingTableChangedBody(String table) {
    return 'You will be $table.';
  }

  @override
  String get bookingMyDishesTitle => 'Your dishes, ready when you arrive';

  @override
  String notificationTableChangedBody(String restaurant, String tables) {
    return 'New table at $restaurant: $tables.';
  }

  @override
  String bookingAddDishFor(String price) {
    return 'Add, $price';
  }

  @override
  String tableWelcome(String restaurant) {
    return 'Welcome to $restaurant';
  }

  @override
  String tableNumber(int number) {
    return 'Table $number';
  }

  @override
  String get tableHowMany => 'How many are you?';

  @override
  String tablePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String tablePeopleOrMore(int count) {
    return '$count people or more';
  }

  @override
  String get tableSeeMenu => 'See the menu';

  @override
  String get tableOrderWithWaiter => 'Choose here, then order with the waiter.';

  @override
  String get tableCodeUnknownTitle => 'This QR code no longer works';

  @override
  String get tableCodeUnknownMessage =>
      'Ask the restaurant for the new QR code of your table.';

  @override
  String get scanLightOn => 'Turn the light on';

  @override
  String get scanLightOff => 'Turn the light off';

  @override
  String get tableSeeMyOrder => 'See my order';

  @override
  String get tableRestaurantClosed =>
      'The restaurant is not taking orders right now.';

  @override
  String get tablePayNowTitle => 'Now, in the app';

  @override
  String get tablePayNowNote => 'The kitchen starts after the payment.';

  @override
  String get tablePayCashTitle => 'At the end, in cash';

  @override
  String get tablePayCashNote => 'The restaurant confirms, then cooks.';

  @override
  String get tableMyOrderTitle => 'My order';

  @override
  String get tableMyDishes => 'My dishes';

  @override
  String get tableHowToPay => 'How do you want to pay?';

  @override
  String get tableOrderAndPay => 'Order and pay';

  @override
  String get tableSendToKitchen => 'Send to the kitchen';

  @override
  String get tableStepSent => 'Sent';

  @override
  String get tableStepKitchen => 'In the kitchen';

  @override
  String get tableStepServed => 'Served at your table';

  @override
  String get tableCancelOrderTitle => 'Cancel this order?';

  @override
  String get tableCancelOrderMessage => 'The restaurant will not prepare it.';

  @override
  String get tableCancelPaidMessage => 'You will get a full refund.';

  @override
  String get tableCancelOrderAction => 'Cancel the order';

  @override
  String get tableKeepOrderAction => 'Keep it';

  @override
  String get tableOrderCancelled => 'Order cancelled';

  @override
  String get tablePayNowAction => 'Pay now';

  @override
  String get tableAddDishes => 'Add dishes';

  @override
  String get tableSeeReceipt => 'See the receipt';

  @override
  String get tableVisitOpen => 'Open';

  @override
  String get tableVisitEnded => 'Ended';

  @override
  String get tablePayCashAtEnd =>
      'Pay in cash at the restaurant before you leave.';

  @override
  String get tablePayTitle => 'Pay';

  @override
  String tablePayAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get tableBillInAppTitle => 'In the app';

  @override
  String get tableBillInAppNote => 'By card, right away.';

  @override
  String get tableBillCashTitle => 'In cash';

  @override
  String get tableBillCashNote => 'The waiter comes to your table.';

  @override
  String get tableCallForCashAction => 'Call the waiter';

  @override
  String get tableCashAskedTitle => 'The restaurant has been told';

  @override
  String tableCashAskedMessage(String amount) {
    return 'Have $amount ready in cash. The waiter is coming.';
  }

  @override
  String get tablePayInAppAction => 'Pay in the app';

  @override
  String get tableStillServingMessage =>
      'One order is not served yet. You can pay after that.';

  @override
  String get tableNothingDueMessage => 'There is nothing left to pay.';

  @override
  String get tableAlreadyYours => 'You are already at this table.';

  @override
  String get tableSeeMyTable => 'See my table';

  @override
  String get tableJoinMessage =>
      'This table is already open. Ask to join your friends.';

  @override
  String get tableJoinAction => 'Join the table';

  @override
  String get tableJoinSentTitle => 'Request sent';

  @override
  String get tableJoinSentMessage =>
      'Someone at the table or the restaurant will let you in.';

  @override
  String get tableJoinCancelAction => 'Cancel the request';

  @override
  String get tableJoinRefused => 'Your request was not accepted.';

  @override
  String get tableJoinUnanswered => 'Nobody answered. You can ask again.';

  @override
  String get tableJoinClosedMessage =>
      'Your request was not accepted. Talk to the waiter.';

  @override
  String get tableJoinRequestNote =>
      'They will be able to order and see your dishes.';

  @override
  String get tableFullMessage => 'This table is full.';

  @override
  String get tableLeaveAction => 'Leave the table';

  @override
  String get tableLeaveTitle => 'Leave this table?';

  @override
  String get tableLeaveMessage =>
      'You will no longer see your friends\' dishes.';

  @override
  String get tableStayAction => 'Stay';

  @override
  String get tablePayBeforeLeavingMessage =>
      'Pay for your dishes before leaving the table.';

  @override
  String get tableShareWhole => 'The whole table';

  @override
  String tableShareWithFriends(String amount, String names) {
    return '$amount, with the dishes of $names';
  }

  @override
  String tableShareNotServed(String amount) {
    return '$amount, once every dish is served';
  }

  @override
  String tableFriendIsPaying(String name) {
    return '$name is paying.';
  }

  @override
  String get tablePaymentInProgressMessage =>
      'Someone else is paying right now.';

  @override
  String get tableCallWaiterTitle => 'Call the waiter';

  @override
  String get tableCallWaiterAction => 'Call';

  @override
  String tableWaiterTold(String reason) {
    return 'The waiter has been told: $reason';
  }

  @override
  String tableWaiterComing(String reason) {
    return 'The waiter is coming: $reason';
  }

  @override
  String get tableOrderBeforeCallingMessage =>
      'Order first, then call the waiter.';

  @override
  String get tableAlreadyCalledMessage => 'The waiter has already been told.';

  @override
  String get tableReadyTitle => 'Welcome, your table is ready';

  @override
  String get tableArrivalNoted => 'Your arrival is noted.';

  @override
  String tableYoursIsElsewhere(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your tables are numbers $numbers.',
      one: 'Your table is number $numbers.',
    );
    return '$_temp0';
  }

  @override
  String tableBookedDishesReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count dishes you chose are already in your order.',
      one: 'The dish you chose is already in your order.',
    );
    return '$_temp0';
  }

  @override
  String tableBookedDishesMissing(String names) {
    return 'No longer on the menu today: $names';
  }

  @override
  String get tableInUseMessage =>
      'This table is already in use. Ask the waiter.';

  @override
  String get tableVisitElsewhereMessage =>
      'You are still at another table. End that visit first.';

  @override
  String get tableVisitClosedMessage =>
      'Your visit has ended. Scan the table again.';

  @override
  String get tableOrderAnsweredMessage =>
      'The restaurant has already answered this order.';

  @override
  String get tableTooManyWaitingMessage =>
      'Wait for the restaurant\'s answer before adding an order.';

  @override
  String get tablePricesChangedMessage =>
      'A price just changed. Choose your dishes again.';

  @override
  String get visitReviewTitle => 'Review your visit';

  @override
  String get notificationTableJoinAskedTitle =>
      'Someone wants to join the table';

  @override
  String get notificationTableJoinAskedBody =>
      'Open the table to accept or decline.';

  @override
  String get notificationTableJoinAcceptedTitle => 'You are at the table';

  @override
  String notificationTableJoinAcceptedBody(String restaurant) {
    return 'You can order at $restaurant.';
  }

  @override
  String get notificationTableJoinRefusedTitle => 'Request declined';

  @override
  String notificationTableJoinRefusedBody(String restaurant) {
    return 'You cannot join this table at $restaurant.';
  }

  @override
  String get notificationTableWaiterComingTitle => 'The waiter is coming';

  @override
  String notificationTableWaiterComingBody(String restaurant) {
    return '$restaurant has seen your call.';
  }

  @override
  String get notificationVisitReviewTitle => 'How was your meal?';

  @override
  String notificationVisitReviewBody(String restaurant) {
    return 'Share your review of $restaurant.';
  }

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get receiptDate => 'Date';

  @override
  String get receiptCustomer => 'Customer';

  @override
  String get receiptTable => 'Table';

  @override
  String get receiptPaidInApp => 'Paid in the app';

  @override
  String get receiptPaidInCash => 'Paid in cash';

  @override
  String get receiptThanks => 'Thank you for your visit';

  @override
  String get receiptDownload => 'Download the receipt';

  @override
  String get receiptSaved => 'Receipt saved to your photos.';

  @override
  String get receiptNotSaved =>
      'The receipt could not be saved. Allow access to photos and try again.';

  @override
  String get notificationTableServedTitle => 'Your order is served';

  @override
  String receiptShareText(String restaurant, String total) {
    return 'Receipt from $restaurant, $total';
  }

  @override
  String notificationTableServedBody(String restaurant) {
    return 'Enjoy your meal at $restaurant.';
  }

  @override
  String get watchTableAction => 'Tell me if a table opens';

  @override
  String get watchTableChange => 'Change my alert';

  @override
  String get watchTableTitle => 'Get an alert';

  @override
  String get watchTableFrom => 'From';

  @override
  String get watchTableUntil => 'Until';

  @override
  String get watchTableNotice =>
      'No table is kept for you: the first person who books gets it.';

  @override
  String get watchTableConfirm => 'Alert me';

  @override
  String get watchTableDone => 'You will be told if a table opens.';

  @override
  String get watchTableStop => 'Stop the alert';

  @override
  String get watchTableStopped => 'Alert stopped';

  @override
  String get watchTablesTitle => 'You will be told';

  @override
  String watchTableHours(String from, String until) {
    return 'between $from and $until';
  }

  @override
  String watchTableOpen(String time) {
    return 'A table is free at $time. Book quickly.';
  }

  @override
  String watchTableBook(String time) {
    return 'Book at $time';
  }

  @override
  String get watchTableIsFree =>
      'A table is already free at these hours. You can book it.';

  @override
  String get watchTableTooMany =>
      'You already wait for 5 tables. Stop one alert to add another.';

  @override
  String get bookAgainAction => 'Book again';

  @override
  String dishesNoLongerSold(String names) {
    return 'No longer on the menu: $names';
  }

  @override
  String get replaceBasketTitle => 'Replace your basket?';

  @override
  String get replaceBasketMessage =>
      'Your basket already has dishes. They will be replaced by this order.';

  @override
  String get replaceBasketAction => 'Replace';

  @override
  String get notificationTableOpenedTitle => 'A table opened';

  @override
  String notificationTableOpenedBody(String restaurant, String when) {
    return '$restaurant, $when. Book quickly: it is not kept for you.';
  }

  @override
  String get extrasPaidAtRestaurant => 'Paid at the restaurant, with the meal';

  @override
  String extraDaysAhead(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String partyForLargerGroup(int guests) {
    return 'More than $guests people? Ask for a party';
  }

  @override
  String get partyTitle => 'Your party';

  @override
  String get partiesTitle => 'Your parties';

  @override
  String get partyFormTitle => 'Request for a group';

  @override
  String get partyMessageTitle => 'Your request';

  @override
  String get partyMessageHint => 'Dishes, room to dance, children…';

  @override
  String get partyPromise =>
      'The restaurant answers with a proposal. Nothing to pay now.';

  @override
  String get partySentMessage =>
      'Request sent. The restaurant will send you a proposal.';

  @override
  String get partyProposalTitle => 'The restaurant\'s proposal';

  @override
  String get partyAcceptAction => 'Accept the proposal';

  @override
  String get partyRefuseAction => 'Decline';

  @override
  String get partyCancelAction => 'Cancel my request';

  @override
  String get partyMessageAction => 'Send a message';

  @override
  String get partyRefuseTitle => 'Give up this party?';

  @override
  String get partyRefuseMessage =>
      'The restaurant will be told. You can send another request.';

  @override
  String get partyAcceptedMessage => 'Your party is booked.';

  @override
  String get partyCancelledMessage => 'Request cancelled';

  @override
  String get partySeeProposal => 'See the proposal';

  @override
  String get partyWaiting => 'Waiting';

  @override
  String get partyToConfirm => 'To confirm';

  @override
  String get partyAccepted => 'Accepted';

  @override
  String get partyDeclined => 'Declined';

  @override
  String get partyCancelled => 'Cancelled';

  @override
  String get partyExpired => 'Closed';

  @override
  String get partyProposalChanged =>
      'The restaurant changed its proposal. Read it again before you answer.';

  @override
  String get partyNoLongerOpen => 'This request is no longer open.';

  @override
  String get partyTooMany => 'You already have three party requests open.';

  @override
  String get partyIsWithRestaurant =>
      'To change a party, write to the restaurant.';

  @override
  String get extraNotOffered =>
      'One of the chosen extras is no longer offered.';

  @override
  String get extraTooLate =>
      'One of the chosen extras must be asked for more days ahead.';

  @override
  String get bookingErrorTableTaken =>
      'The restaurant no longer has room at that time. Write to them to find another time.';

  @override
  String get notificationPartyProposedTitle => 'The restaurant answered';

  @override
  String notificationPartyProposedBody(String restaurant) {
    return 'The proposal from $restaurant is ready. Accept it to keep the date.';
  }

  @override
  String get notificationPartyDeclinedTitle => 'Party request declined';

  @override
  String get notificationPartyUnansweredTitle =>
      'No answer to your party request';

  @override
  String notificationPartyUnansweredBody(String restaurant) {
    return '$restaurant did not answer in time.';
  }

  @override
  String get loyaltyTitle => 'My loyalty cards';

  @override
  String loyaltyCount(int visits, int needed) {
    return '$visits of $needed';
  }

  @override
  String loyaltyVisitsLeft(int left, String dish) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left more visits',
      one: '1 more visit',
    );
    return '$_temp0 before your free dish: $dish';
  }

  @override
  String get loyaltyOneVisitADay => 'One visit a day';

  @override
  String loyaltyConditions(String amount) {
    return 'One visit a day, from $amount';
  }

  @override
  String get loyaltyGiftUnit => 'free dish';

  @override
  String loyaltyGiftUntil(String date) {
    return 'Until $date';
  }

  @override
  String get loyaltyGiftReady => 'Ready';

  @override
  String get loyaltyHowToUse =>
      'Order this dish and it is deducted. At the table, ask the waiter.';

  @override
  String get loyaltyEmpty => 'No card yet';

  @override
  String get loyaltyEmptyMessage =>
      'Your card starts with your first paid order at a restaurant that offers one.';

  @override
  String checkoutGiftUsed(String dish) {
    return 'Your $dish is free';
  }

  @override
  String checkoutGiftWaiting(String dish) {
    return 'A free dish is waiting for you: $dish';
  }

  @override
  String get checkoutGiftAddDish => 'Add this dish to your basket to use it.';

  @override
  String checkoutGiftAddFood(String amount) {
    return 'Add $amount of dishes to use it.';
  }

  @override
  String get checkoutGiftKept =>
      'Another discount saves you more. Your free dish stays available.';

  @override
  String checkoutGiftLine(String dish) {
    return 'Free dish: $dish';
  }

  @override
  String get notificationLoyaltyGiftWonTitle =>
      'A free dish is waiting for you';

  @override
  String notificationLoyaltyGiftWonBody(String dish, String restaurant) {
    return '$dish at $restaurant. Valid for 60 days.';
  }

  @override
  String get notificationLoyaltyGiftEndsTitle => 'Your free dish ends soon';

  @override
  String notificationLoyaltyGiftEndsBody(String dish, String restaurant) {
    return '$dish at $restaurant. Less than a week left.';
  }
}
