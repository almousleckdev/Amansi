// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Naddina Vendor';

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
      'Register your restaurant here in a few minutes.';

  @override
  String get registerAction => 'Register my restaurant';

  @override
  String get notRegisteredTitle => 'No restaurant for this number';

  @override
  String get notRegisteredMessage =>
      'This number is not linked to any restaurant. Register yours, or sign in with another number.';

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
  String get cancelAction => 'Cancel';

  @override
  String get retryAction => 'Try again';

  @override
  String get accountClosedMessage =>
      'This account no longer has access to the restaurant. Contact your manager or Naddina.';

  @override
  String get passwordNotSetMessage =>
      'This account has no password yet. Sign in with a code.';

  @override
  String get newOrdersTab => 'New';

  @override
  String kitchenTab(int count) {
    return 'Kitchen $count';
  }

  @override
  String readyTab(int count) {
    return 'Ready $count';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get newOrdersEmptyTitle => 'No new orders';

  @override
  String get newOrdersEmptyMessage => 'Paid orders arrive here.';

  @override
  String get kitchenEmptyTitle => 'Nothing in the kitchen';

  @override
  String get kitchenEmptyMessage => 'The orders you accept move here.';

  @override
  String get readyEmptyTitle => 'No order is ready';

  @override
  String get readyEmptyMessage => 'Finished orders wait for the rider here.';

  @override
  String get historyEmptyTitle => 'No finished orders';

  @override
  String get historyEmptyMessage =>
      'Delivered, refused and cancelled orders stay here.';

  @override
  String get newOrderAlertTitle => 'New order';

  @override
  String get newOrderAlertMessage => 'You received a new order.';

  @override
  String get notificationsBlockedMessage =>
      'Notifications are blocked, so orders do not ring. Allow them in the phone settings.';

  @override
  String get ordersOutdatedMessage =>
      'Connection lost. New orders are not showing.';

  @override
  String get timeLeftCaption => 'left';

  @override
  String get minutesCaption => 'min';

  @override
  String get paidNow => 'Paid just now';

  @override
  String paidAgo(int minutes) {
    return 'Paid $minutes min ago';
  }

  @override
  String expectedAt(String time) {
    return 'Expected at $time';
  }

  @override
  String get notStarted => 'Accepted, not started';

  @override
  String get readyNow => 'Ready just now';

  @override
  String readySince(int minutes) {
    return 'Ready for $minutes min';
  }

  @override
  String readyAt(String time) {
    return 'Ready at $time';
  }

  @override
  String deliveredAt(String time) {
    return 'Delivered at $time';
  }

  @override
  String get lateLabel => 'Late';

  @override
  String get hurryLabel => 'Customer in a hurry';

  @override
  String get acceptAction => 'Accept';

  @override
  String acceptInAction(int minutes) {
    return 'Accept, $minutes min';
  }

  @override
  String get refuseAction => 'Refuse';

  @override
  String get startAction => 'Start preparing';

  @override
  String get markReadyAction => 'Order ready';

  @override
  String get cancelOrderAction => 'Cancel the order';

  @override
  String get orderAcceptedMessage => 'Order accepted';

  @override
  String get orderRefusedMessage => 'Order refused, the customer is refunded';

  @override
  String get orderStartedMessage => 'Preparation started';

  @override
  String get orderReadyMessage => 'Order ready';

  @override
  String get orderCancelledMessage =>
      'Order cancelled, the customer is refunded';

  @override
  String get orderChangedMessage =>
      'This order has just changed. The screen is up to date.';

  @override
  String get orderNoLongerWaiting => 'This order no longer needs an answer.';

  @override
  String get newOrderTitle => 'New order';

  @override
  String get preparationQuestion => 'Ready in how long?';

  @override
  String minutesOption(int minutes) {
    return '$minutes min';
  }

  @override
  String refuseTitle(String code) {
    return 'Refuse order $code?';
  }

  @override
  String cancelTitle(String code) {
    return 'Cancel order $code?';
  }

  @override
  String get refundNotice =>
      'The customer sees your reason and is refunded in full.';

  @override
  String get soldOutReason => 'A dish is sold out';

  @override
  String get tooBusyReason => 'Too many orders right now';

  @override
  String get closingReason => 'We are about to close';

  @override
  String get otherReason => 'Another reason';

  @override
  String get messageToCustomer => 'Message to the customer';

  @override
  String get refuseAndRefundAction => 'Refuse and refund';

  @override
  String get cancelAndRefundAction => 'Cancel and refund';

  @override
  String get keepOrderAction => 'Keep the order';

  @override
  String orderTitle(String code) {
    return 'Order $code';
  }

  @override
  String get dishesTitle => 'Dishes';

  @override
  String get dishesTotal => 'Total for your dishes';

  @override
  String lineQuantity(int quantity) {
    return '$quantity×';
  }

  @override
  String get handoverTitle => 'Before handing over the bag';

  @override
  String handoverMessage(String code) {
    return 'Check the number with the rider: $code.';
  }

  @override
  String get deliveredTodayTitle => 'Delivered today';

  @override
  String get statusPlaced => 'Waiting for your answer';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusPreparing => 'Being prepared';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusRejected => 'Refused';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get referenceFact => 'Reference';

  @override
  String get paidFact => 'Paid';

  @override
  String get preparingFact => 'Preparation started';

  @override
  String get closeAction => 'Close';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get goOnlineAction => 'Go online';

  @override
  String get goOfflineAction => 'Go offline';

  @override
  String goOfflineTitle(String name) {
    return 'Take $name offline?';
  }

  @override
  String get goOfflineMessage =>
      'Customers can no longer order until you go back online. Orders already received stay here.';

  @override
  String get chooseLocationTitle => 'Which location?';

  @override
  String locationOnline(String name) {
    return '$name: online';
  }

  @override
  String locationOffline(String name) {
    return '$name: offline';
  }

  @override
  String get riderTitle => 'Rider';

  @override
  String get riderComing => 'On the way to you';

  @override
  String get riderAtRestaurant => 'Waiting at your restaurant';

  @override
  String get riderOnTheWay => 'On the way to the customer';

  @override
  String get riderAtCustomer => 'At the customer\'s door';

  @override
  String get riderNotAssignedMessage =>
      'The rider appears here as soon as one accepts the delivery.';

  @override
  String get riderUnavailableMessage => 'The rider cannot be shown right now.';

  @override
  String get riderPositionStale =>
      'The rider\'s position is not updating at the moment.';

  @override
  String get registrationPhoneMessage =>
      'Let\'s check your number first. You will use it to sign in.';

  @override
  String get businessSectionTitle => 'Your restaurant';

  @override
  String get displayNameHint => 'Name shown to customers';

  @override
  String get legalNameHint => 'Legal business name';

  @override
  String get businessPhoneHint => 'Restaurant phone';

  @override
  String get businessPhoneInvalid => 'The number must have 8 digits';

  @override
  String get businessEmailHint => 'Restaurant email';

  @override
  String get businessEmailInvalid => 'Incorrect email address';

  @override
  String get businessTypeHint => 'Business type';

  @override
  String get mainCategoryHint => 'Main category';

  @override
  String get categoriesUnavailable =>
      'Categories unavailable. Tap to try again.';

  @override
  String get specialitiesLabel =>
      'What do you offer? Tap everything that applies.';

  @override
  String get typeRestaurant => 'Restaurant';

  @override
  String get typeFastFood => 'Fast food';

  @override
  String get typeCoffeeShop => 'Coffee shop';

  @override
  String get typeBakery => 'Bakery and pastry shop';

  @override
  String get typeDessertShop => 'Ice cream and desserts';

  @override
  String get typeFoodTruck => 'Food truck';

  @override
  String get typeGroceryStore => 'Grocery store or supermarket';

  @override
  String get typeFreshMarket =>
      'Fresh market (butcher, fishmonger, greengrocer)';

  @override
  String get typeFloristGiftShop => 'Florist or gift shop';

  @override
  String get typeOther => 'Other';

  @override
  String get addressSectionTitle => 'Address and hours';

  @override
  String get neighborhoodHint => 'Neighborhood (e.g. Badalabougou)';

  @override
  String get positionHint => 'Search your address on the map';

  @override
  String get positionTitle => 'Restaurant position';

  @override
  String get positionChosen => 'Position chosen';

  @override
  String get cityHint => 'City';

  @override
  String get openingHoursTitle => 'Opening hours';

  @override
  String get sameHoursAction => 'Same hours every day';

  @override
  String get noOpenDayMessage => 'Choose at least one open day';

  @override
  String get closedDayLabel => 'Closed';

  @override
  String get sameTimeMessage => 'Opening and closing times must be different';

  @override
  String get closesNextDayMessage => 'Closes the next day';

  @override
  String get doneAction => 'Done';

  @override
  String get ownerSectionTitle => 'Owner';

  @override
  String get ownerNameHint => 'Owner\'s full name';

  @override
  String get ownerIdTypeHint => 'Identity document';

  @override
  String get nationalIdLabel => 'Identity card';

  @override
  String get passportLabel => 'Passport';

  @override
  String get documentsSectionTitle => 'Documents to provide';

  @override
  String get certificateLabel => 'Business registration certificate';

  @override
  String get ownerIdFrontLabel => 'Identity document (front)';

  @override
  String get ownerIdBackLabel => 'Identity document (back)';

  @override
  String get logoLabel => 'Logo';

  @override
  String get documentToAdd => 'To add';

  @override
  String get documentOptional => 'Optional';

  @override
  String get filesTooLargeMessage =>
      'Your files are over 14 MB in total. Choose a lighter file.';

  @override
  String get continueAction => 'Continue';

  @override
  String get registrationPasswordTitle => 'Choose your password';

  @override
  String get registrationPasswordMessage =>
      'You will use it to sign in on this phone and on your computer.';

  @override
  String get sendApplicationAction => 'Send my application';

  @override
  String get addressNotSavedMessage =>
      'Your application was sent, but the address could not be saved. Try again.';

  @override
  String get retryAddressAction => 'Save the address';

  @override
  String get registrationExpiredMessage =>
      'Your verification has expired. Start again with your number.';

  @override
  String get menuAddAction => 'Add';

  @override
  String get menuSearchAction => 'Search for a dish';

  @override
  String get menuSearchHint => 'Dish name';

  @override
  String menuFilterAll(int count) {
    return 'All $count';
  }

  @override
  String menuFilterAvailable(int count) {
    return 'Available $count';
  }

  @override
  String menuFilterSoldOut(int count) {
    return 'Sold out $count';
  }

  @override
  String get menuOtherDishes => 'Other';

  @override
  String get menuEmptyTitle => 'Your menu is empty';

  @override
  String get menuEmptyMessage =>
      'Add your first dish to start receiving orders.';

  @override
  String get menuEmptyStaffMessage => 'The owner or a manager can add dishes.';

  @override
  String get menuNoResultTitle => 'No dish found';

  @override
  String get dishSoldOut => 'Sold out';

  @override
  String dishChoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '1 option',
      zero: 'No options',
    );
    return '$_temp0';
  }

  @override
  String dishAvailableLabel(String name) {
    return '$name available';
  }

  @override
  String get newDishTitle => 'New dish';

  @override
  String get dishAvailableTitle => 'Available';

  @override
  String get dishAvailableMessage => 'Customers can order it.';

  @override
  String get dishSoldOutMessage => 'Customers no longer see it.';

  @override
  String get dishPhotosTitle => 'Photos';

  @override
  String dishPhotosMessage(int count, int maximum) {
    return 'The first photo is the one customers see first. $count of $maximum.';
  }

  @override
  String get addPhotoAction => 'Add a photo';

  @override
  String get removePhotoAction => 'Remove the photo';

  @override
  String get dishDetailsTitle => 'The dish';

  @override
  String get dishNameLabel => 'Name';

  @override
  String get dishNameHint => 'E.g. Chicken yassa';

  @override
  String get dishPriceLabel => 'Price';

  @override
  String get dishPriceHint => 'E.g. 3000';

  @override
  String get dishDescriptionLabel => 'Description (optional)';

  @override
  String get dishDescriptionHint =>
      'E.g. Marinated chicken, onions, white rice';

  @override
  String get dishCategoryLabel => 'Category';

  @override
  String get dishCategoryHint => 'Choose a category';

  @override
  String get dishSectionsLabel => 'Sections of your menu (optional)';

  @override
  String get dishChoicesTitle => 'Options';

  @override
  String get dishChoicesMessage =>
      'Size, side, extras: what the customer chooses with this dish.';

  @override
  String get dishChoicesAfterSaving =>
      'Save the dish first. You can then add a size, a side or extras.';

  @override
  String get addChoiceAction => 'Add an option';

  @override
  String get saveAction => 'Save';

  @override
  String get dishAddedMessage => 'Dish added. You can now add options.';

  @override
  String get dishSavedMessage => 'Dish saved';

  @override
  String get newChoiceTitle => 'New option';

  @override
  String get choiceNameLabel => 'Option name';

  @override
  String get choiceNameHint => 'E.g. Side';

  @override
  String get choiceCountLabel => 'The customer can choose';

  @override
  String get choiceOneAction => 'Only one';

  @override
  String get choiceSeveralAction => 'Several';

  @override
  String get choiceRequiredTitle => 'Required choice';

  @override
  String get choiceRequiredMessage => 'The customer must choose to order.';

  @override
  String get choiceMinimumLabel => 'At least';

  @override
  String get choiceMaximumLabel => 'At most';

  @override
  String get choiceOptionsTitle => 'The choices';

  @override
  String get choiceOptionsMessage =>
      'Enter an extra price if the choice costs more. Leave it empty if it is included.';

  @override
  String get optionNameHint => 'E.g. White rice';

  @override
  String get optionPriceHint => '0';

  @override
  String get addOptionAction => 'Add a choice';

  @override
  String get removeOptionAction => 'Remove this choice';

  @override
  String get removeChoiceAction => 'Delete';

  @override
  String removeChoiceTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get removeChoiceMessage =>
      'Customers can no longer choose it with this dish.';

  @override
  String get choiceSavedMessage => 'Option saved';

  @override
  String get choiceRemovedMessage => 'Option deleted';

  @override
  String get choiceRuleOneRequired => 'One required choice';

  @override
  String get choiceRuleOneOptional => 'One optional choice';

  @override
  String choiceRuleExactly(int count) {
    return '$count required choices';
  }

  @override
  String choiceRuleBetween(int minimum, int maximum) {
    return '$minimum to $maximum choices';
  }

  @override
  String choiceRuleUpTo(int maximum) {
    return 'Up to $maximum choices';
  }

  @override
  String choiceSummary(String rule, String options) {
    return '$rule: $options';
  }

  @override
  String get leaveWithoutSavingTitle => 'Leave without saving?';

  @override
  String get leaveWithoutSavingMessage => 'Your changes will be lost.';

  @override
  String get leaveWithoutSavingAction => 'Leave';

  @override
  String get keepEditingAction => 'Keep editing';

  @override
  String get statusPaused => 'Paused';

  @override
  String locationPaused(String name) {
    return '$name: paused';
  }

  @override
  String get orderingOpenTitle => 'Open for orders';

  @override
  String get orderingOpenMessage => 'Customers can order.';

  @override
  String orderingClosesAt(String time) {
    return 'Closes at $time';
  }

  @override
  String get orderingOutsideTitle => 'Outside opening hours';

  @override
  String get orderingOutsideMessage => 'Customers cannot order.';

  @override
  String orderingOpensAt(String time) {
    return 'Opens at $time';
  }

  @override
  String orderingOpensOn(String day, String time) {
    return 'Opens on $day at $time';
  }

  @override
  String get orderingPausedMessage =>
      'The kitchen is overloaded. Customers cannot order until you resume.';

  @override
  String get orderingClosedTitle => 'Closed for orders';

  @override
  String get orderingClosedMessage =>
      'Customers cannot order until you reopen.';

  @override
  String get orderingChangeAction => 'Change';

  @override
  String get orderingSheetTitle => 'Receive orders';

  @override
  String orderingSheetMessage(String name) {
    return 'For $name only.';
  }

  @override
  String get orderingOpenAction => 'Open';

  @override
  String get orderingPauseAction => 'Pause';

  @override
  String get orderingCloseAction => 'Close for orders';

  @override
  String kitchenContinues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Your $count orders in the kitchen continue. Finish them as usual.',
      one: 'Your order in the kitchen continues. Finish it as usual.',
    );
    return '$_temp0';
  }

  @override
  String get todaySales => 'Today\'s sales';

  @override
  String get todayOrders => 'orders';

  @override
  String get todayAverage => 'average order';

  @override
  String get ratingCaption => 'rating';

  @override
  String get figuresUnavailable => 'Figures unavailable. Tap to try again.';

  @override
  String get myRestaurantTitle => 'My restaurant';

  @override
  String get profileTitle => 'Profile';

  @override
  String get hoursTitle => 'Hours';

  @override
  String get teamTitle => 'Team';

  @override
  String get hoursSavedMessage => 'Hours saved';

  @override
  String hoursFor(String name) {
    return 'Hours, $name';
  }

  @override
  String get profilePhotosTitle => 'Photos';

  @override
  String get coverLabel => 'Cover photo';

  @override
  String get replacePhotoAction => 'Replace the photo';

  @override
  String get photoSavedMessage => 'Photo saved';

  @override
  String get photoRemovedMessage => 'Photo removed';

  @override
  String get profileDetailsTitle => 'Information for customers';

  @override
  String get displayNameLabel => 'Name shown to customers';

  @override
  String get businessDescriptionLabel => 'Description (optional)';

  @override
  String get businessDescriptionHint => 'E.g. Home-made Malian food';

  @override
  String get businessPhoneLabel => 'Restaurant phone';

  @override
  String get businessEmailLabel => 'Restaurant email';

  @override
  String get legalNameLabel => 'Legal business name';

  @override
  String get profileSavedMessage => 'Profile saved';

  @override
  String get ownerRole => 'Owner';

  @override
  String get managerRole => 'Manager';

  @override
  String get staffRole => 'Staff';

  @override
  String get managerRoleMessage =>
      'Manages the menu, hours, profile and staff.';

  @override
  String get staffRoleMessage =>
      'Sees the menu, handles orders and marks a dish sold out.';

  @override
  String memberSelf(String role) {
    return '$role, you';
  }

  @override
  String get memberInactive => 'Deactivated';

  @override
  String get teamEmptyTitle => 'Nobody yet';

  @override
  String get teamEmptyMessage =>
      'Add a person to give them access to the restaurant.';

  @override
  String get addMemberAction => 'Add a person';

  @override
  String get addMemberTitle => 'Add a person';

  @override
  String get addMemberMessage =>
      'Give them this temporary password. They will choose their own when they first sign in.';

  @override
  String get memberPhoneHint => 'Phone number';

  @override
  String get temporaryPasswordHint => 'Temporary password';

  @override
  String get memberAddedMessage => 'Person added';

  @override
  String get memberPhoneTaken =>
      'A restaurant account already exists for this number.';

  @override
  String get makeManagerAction => 'Make manager';

  @override
  String get makeStaffAction => 'Make staff';

  @override
  String makeManagerTitle(String phone) {
    return 'Make $phone a manager?';
  }

  @override
  String makeStaffTitle(String phone) {
    return 'Make $phone staff?';
  }

  @override
  String get resetPasswordAction => 'New password';

  @override
  String get resetPasswordTitle => 'New password';

  @override
  String resetPasswordMessage(String phone) {
    return 'For $phone. Give them this temporary password. They will choose their own at the next sign-in.';
  }

  @override
  String get passwordResetMessage => 'Password changed';

  @override
  String get deactivateMemberAction => 'Deactivate';

  @override
  String deactivateMemberTitle(String phone) {
    return 'Deactivate $phone?';
  }

  @override
  String get deactivateMemberMessage =>
      'This person will lose access to the restaurant. You can reactivate them.';

  @override
  String get reactivateMemberAction => 'Reactivate';

  @override
  String reactivateMemberTitle(String phone) {
    return 'Reactivate $phone?';
  }

  @override
  String get reactivateMemberMessage =>
      'This person will have access to the restaurant again.';

  @override
  String get removeMemberAction => 'Remove from the team';

  @override
  String removeMemberTitle(String phone) {
    return 'Remove $phone from the team?';
  }

  @override
  String get removeMemberMessage =>
      'Their restaurant account will be deleted. This cannot be undone.';

  @override
  String get teamUpdatedMessage => 'Team updated';

  @override
  String get teamChangedMessage =>
      'This change is no longer possible. The list is up to date.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications yet.';

  @override
  String get notificationDetailTitle => 'Notification';

  @override
  String get notificationUnknownTitle => 'New notification';

  @override
  String get notificationDateFact => 'Date';

  @override
  String get notificationOrderFact => 'Order';

  @override
  String get notificationPlaceFact => 'Location';

  @override
  String get notificationTableFact => 'Table booked for';

  @override
  String get notificationGuestsFact => 'Guests';

  @override
  String get notificationNewOrderTitle => 'New order';

  @override
  String notificationNewOrderMessage(String reference) {
    return 'Order $reference is waiting for your answer.';
  }

  @override
  String get notificationOrderCancelledByCustomerTitle => 'Order cancelled';

  @override
  String notificationOrderCancelledByCustomerMessage(String reference) {
    return 'The customer cancelled order $reference.';
  }

  @override
  String get notificationRiderAssignedTitle => 'Rider found';

  @override
  String notificationRiderAssignedMessage(String reference) {
    return 'A rider is coming to collect order $reference.';
  }

  @override
  String get notificationRiderAtRestaurantTitle => 'The rider is here';

  @override
  String notificationRiderAtRestaurantMessage(String reference) {
    return 'They are waiting for order $reference.';
  }

  @override
  String get notificationOrderHandedToRiderTitle => 'Order on its way';

  @override
  String notificationOrderHandedToRiderMessage(String reference) {
    return 'The rider collected order $reference.';
  }

  @override
  String get notificationOrderReachedCustomerTitle => 'Order delivered';

  @override
  String notificationOrderReachedCustomerMessage(String reference) {
    return 'Order $reference was delivered to the customer.';
  }

  @override
  String get notificationRiderLeftTitle => 'Rider unavailable';

  @override
  String notificationRiderLeftMessage(String reference) {
    return 'The rider gave up order $reference. We are looking for another one.';
  }

  @override
  String get notificationRiderNotFoundTitle => 'No rider found';

  @override
  String notificationRiderNotFoundMessage(String reference) {
    return 'Order $reference is waiting for a rider. Our team has been told.';
  }

  @override
  String get notificationOrderUnansweredTitle =>
      'Order cancelled without an answer';

  @override
  String notificationOrderUnansweredMessage(String reference) {
    return 'Order $reference got no answer in time and was cancelled.';
  }

  @override
  String get notificationBookingRequestedTitle => 'New booking';

  @override
  String get notificationBookingRequestedMessage =>
      'A customer wants to book a table.';

  @override
  String get notificationBookingChangedTitle => 'Booking changed';

  @override
  String get notificationBookingChangedMessage =>
      'A customer changed their booking. Please answer it.';

  @override
  String get notificationBookingCancelledTitle => 'Booking cancelled';

  @override
  String get notificationBookingCancelledMessage =>
      'A customer cancelled their booking.';

  @override
  String get notificationReviewReceivedTitle => 'New review';

  @override
  String notificationReviewReceivedMessage(String rating) {
    return 'A customer rated you $rating out of 5.';
  }

  @override
  String get notificationSubscriptionDueSoonTitle => 'Subscription due soon';

  @override
  String notificationSubscriptionDueSoonMessage(String date) {
    return 'Your subscription is due by $date.';
  }

  @override
  String get notificationSubscriptionOverdueTitle => 'Subscription payment due';

  @override
  String notificationSubscriptionOverdueMessage(String date) {
    return 'Pay before $date to avoid being suspended.';
  }

  @override
  String get notificationSubscriptionLapsedTitle => 'Subscription unpaid';

  @override
  String get notificationSubscriptionLapsedMessage =>
      'Your restaurant is suspended until the subscription is paid.';

  @override
  String get notificationSubscriptionPaidTitle => 'Payment received';

  @override
  String notificationSubscriptionPaidMessage(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months were added',
      one: 'One month was added',
    );
    return '$_temp0 to your subscription.';
  }

  @override
  String get notificationBusinessApprovedTitle => 'Restaurant approved';

  @override
  String get notificationBusinessApprovedMessage =>
      'Your restaurant can receive orders.';

  @override
  String get notificationBusinessRejectedTitle => 'Application declined';

  @override
  String get notificationBusinessRejectedMessage =>
      'Your application was not accepted.';

  @override
  String get notificationBusinessSuspendedTitle => 'Restaurant suspended';

  @override
  String get notificationBusinessSuspendedMessage =>
      'Customers no longer see your restaurant.';

  @override
  String get notificationBusinessReactivatedTitle => 'Restaurant reactivated';

  @override
  String get notificationBusinessReactivatedMessage =>
      'Customers can see your restaurant again.';

  @override
  String get notificationBusinessDeactivatedTitle => 'Restaurant deactivated';

  @override
  String get notificationBusinessDeactivatedMessage =>
      'Customers no longer see your restaurant.';

  @override
  String get notificationOfferApprovedTitle => 'Offer approved';

  @override
  String notificationOfferApprovedMessage(String offer) {
    return 'Your offer \"$offer\" was approved.';
  }

  @override
  String get notificationOfferRejectedTitle => 'Offer declined';

  @override
  String notificationOfferRejectedMessage(String offer) {
    return 'Your offer \"$offer\" was not approved.';
  }

  @override
  String get messageCustomerAction => 'Message the customer';

  @override
  String get messageRiderAction => 'Message the rider';

  @override
  String get supportTile => 'Naddina support';

  @override
  String get chatUnavailableMessage =>
      'This conversation is not available right now.';

  @override
  String get bookingsTitle => 'Bookings';

  @override
  String get bookingTitle => 'Booking';

  @override
  String get noBookingRequestsTitle => 'No requests';

  @override
  String get noBookingRequestsMessage => 'Table requests will appear here.';

  @override
  String get noPastBookingsTitle => 'No past bookings';

  @override
  String get noPastBookingsMessage =>
      'Past, declined and cancelled bookings will appear here.';

  @override
  String get bookingAcceptedMessage => 'Booking accepted';

  @override
  String get bookingDeclinedMessage => 'Request declined';

  @override
  String get bookingCancelledMessage => 'Booking cancelled';

  @override
  String get declineBookingTitle => 'Decline this request?';

  @override
  String get declineBookingAction => 'Decline the request';

  @override
  String get cancelBookingTitle => 'Cancel this booking?';

  @override
  String get cancelBookingAction => 'Cancel the booking';

  @override
  String get keepBookingAction => 'Keep the booking';

  @override
  String get customerReadsReason => 'The customer will read your reason.';

  @override
  String get fullyBookedReason => 'We are fully booked';

  @override
  String get closedThatDayReason => 'We will be closed';

  @override
  String get callCustomerAction => 'Call the customer';

  @override
  String get bookingReceivedFact => 'Request received';

  @override
  String get nothingPaidNotice => 'Nothing is paid in advance.';

  @override
  String get bookingSlotFullMessage =>
      'There are not enough seats left at that time.';

  @override
  String get bookingPassedMessage => 'The time of this booking has passed.';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get allReviewsTab => 'All';

  @override
  String get unansweredReviewsTab => 'To answer';

  @override
  String get answeredReviewsTab => 'Answered';

  @override
  String get noReviewsTitle => 'No reviews here';

  @override
  String get noReviewsMessage =>
      'Reviews from your customers will appear here.';

  @override
  String get replyAction => 'Reply';

  @override
  String get editReplyAction => 'Edit the reply';

  @override
  String replyTitle(String name) {
    return 'Reply to $name';
  }

  @override
  String get replyIsPublic => 'Your reply is public.';

  @override
  String get yourReplyTitle => 'Your reply';

  @override
  String get publishReplyAction => 'Publish the reply';

  @override
  String get replyPublishedMessage => 'Reply published';

  @override
  String get reviewRemovedLabel => 'Removed by Naddina';

  @override
  String get reviewReportedLabel => 'Reported';

  @override
  String get reviewHiddenMessage => 'Naddina removed this review.';

  @override
  String get reviewAlreadyReportedMessage =>
      'You already reported this review.';

  @override
  String get moneyTitle => 'Money';

  @override
  String get salesTitle => 'Sales';

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get paymentsTitle => 'Payments';

  @override
  String get subscriptionTitle => 'Subscription';

  @override
  String periodDays(int count) {
    return '$count days';
  }

  @override
  String get periodThisMonth => 'This month';

  @override
  String changeSincePrevious(String change) {
    return '$change compared with the period before';
  }

  @override
  String get ordersFact => 'Orders';

  @override
  String get averageOrderFact => 'Average order';

  @override
  String get busiestHourFact => 'Busiest hour';

  @override
  String busiestHourValue(String day, String from, String to) {
    return '$day, $from to $to';
  }

  @override
  String ordersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
      zero: 'no orders',
    );
    return '$_temp0';
  }

  @override
  String soldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sold',
    );
    return '$_temp0';
  }

  @override
  String get salesByDayTitle => 'Sales by day';

  @override
  String get touchABarHint => 'Touch a bar to see the day.';

  @override
  String daySalesLine(String day, String amount, String orders) {
    return '$day: $amount, $orders';
  }

  @override
  String get bestDishesTitle => 'Best-selling dishes';

  @override
  String get byLocationTitle => 'By location';

  @override
  String get noSalesTitle => 'No sales in this period';

  @override
  String get noSalesMessage => 'Paid orders will appear here.';

  @override
  String get salesNote =>
      'Price of the dishes in paid orders that were not cancelled. Delivery and Naddina\'s commission are not counted.';

  @override
  String get netEarningsLabel => 'Earnings after refunds';

  @override
  String get grossSalesFact => 'Before refunds';

  @override
  String get refundedFact => 'Refunded to customers';

  @override
  String get keptOrdersFact => 'Orders kept';

  @override
  String get lifetimeEarningsLabel => 'Earned since you joined';

  @override
  String get paidOrdersFact => 'Paid orders';

  @override
  String get earningsNote =>
      'You keep 100% of the price of your dishes. The customer pays delivery and Naddina\'s commission on top. An order counts on the day it is paid.';

  @override
  String get payoutsNote =>
      'Payouts from Naddina are not available in the app yet.';

  @override
  String get allPaymentsFilter => 'All';

  @override
  String get paidPaymentsFilter => 'Paid';

  @override
  String get refundedPaymentsFilter => 'Refunded';

  @override
  String get paymentPaid => 'Paid';

  @override
  String get paymentRefunded => 'Refunded';

  @override
  String get refundInProgress => 'Refund in progress';

  @override
  String get collectedLabel => 'Paid by customers';

  @override
  String get paymentsCountFact => 'Number of payments';

  @override
  String get paymentsNote =>
      'This total includes delivery and Naddina\'s commission. In the list, the amount on the right is your share: the price of your dishes.';

  @override
  String customerPaidDetail(String amount) {
    return 'Paid by the customer: $amount';
  }

  @override
  String get unknownOrderTitle => 'Order';

  @override
  String get noPaymentsTitle => 'No payments';

  @override
  String get noPaymentsMessage =>
      'Payments from your customers will appear here. Try another period.';

  @override
  String get subscriptionCurrent => 'Up to date';

  @override
  String get subscriptionDue => 'Payment due';

  @override
  String get subscriptionLapsed => 'Unpaid';

  @override
  String subscriptionDueMessage(String date) {
    return 'Pay before $date to keep your restaurant open.';
  }

  @override
  String get subscriptionLapsedMessage =>
      'Your restaurant is hidden from customers until you pay.';

  @override
  String get monthlyFeeLabel => 'Monthly subscription';

  @override
  String get nextPaymentFact => 'Next payment';

  @override
  String get suspendedAfterFact => 'Suspended if unpaid after';

  @override
  String get howToPaySubscription =>
      'To pay, contact Naddina. The date changes as soon as your payment is recorded.';

  @override
  String get subscriptionPaymentsTitle => 'Subscription payments';

  @override
  String get noSubscriptionPayments => 'No payment recorded yet.';

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String coveredPeriod(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String receivedOn(String date) {
    return 'Received on $date';
  }

  @override
  String paymentReference(String reference) {
    return 'Ref. $reference';
  }

  @override
  String get openSubscriptionAction => 'View the subscription';

  @override
  String get deliveriesTitle => 'Deliveries';

  @override
  String get noDeliveriesTitle => 'No deliveries';

  @override
  String get noDeliveriesMessage =>
      'A delivery appears here as soon as an order is ready.';

  @override
  String get deliverySearchingRider => 'Looking for a rider';

  @override
  String get deliveryNoRider => 'No rider found';

  @override
  String get deliveryDestination => 'Destination';

  @override
  String get deliveryDistance => 'Distance';

  @override
  String get addressesTitle => 'Addresses';

  @override
  String get addressTitle => 'Address';

  @override
  String get noAddressTitle => 'No address';

  @override
  String get noAddressMessage => 'Add an address so customers can find you.';

  @override
  String get addAddressAction => 'Add an address';

  @override
  String get editAddressAction => 'Edit the address';

  @override
  String get newAddressTitle => 'New address';

  @override
  String get addressSavedMessage => 'Address saved';

  @override
  String get addressAddedMessage => 'Address added. Open it to receive orders.';

  @override
  String get helpAndSettingsTitle => 'Help and settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get notificationSettingsTitle => 'Notifications';

  @override
  String get pushToggleSubtitle =>
      'New orders, deliveries, bookings, reviews and messages';

  @override
  String get pushBlockedHint =>
      'Notifications are blocked on this phone. Turn them on in the phone settings to receive new orders.';

  @override
  String get pushOffWarning =>
      'While notifications are off you will not be told about new orders when the app is closed.';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordDescription =>
      'Your other device will be logged out.';

  @override
  String get passwordChangedMessage => 'Password changed';

  @override
  String get promotionsTitle => 'Promotions';

  @override
  String get offersTab => 'Offers';

  @override
  String get couponsTab => 'Coupons';

  @override
  String get campaignsTab => 'Campaigns';

  @override
  String get offerTitle => 'Offer';

  @override
  String get couponTitle => 'Coupon';

  @override
  String get campaignTitle => 'Campaign';

  @override
  String get newOfferAction => 'New promotion';

  @override
  String get newCouponAction => 'New coupon';

  @override
  String get newCampaignAction => 'New campaign';

  @override
  String get noOffersTitle => 'No offer yet';

  @override
  String get noOffersMessage =>
      'An offer applies by itself when the order meets its conditions.';

  @override
  String get noCouponsTitle => 'No coupon yet';

  @override
  String get noCouponsMessage =>
      'A coupon is a code the customer enters when paying.';

  @override
  String get noCampaignsTitle => 'No campaign yet';

  @override
  String get noCampaignsMessage =>
      'A campaign groups your offers and coupons, to follow what they cost and stop them all at once.';

  @override
  String get offerDraftStatus => 'Draft';

  @override
  String get offerActiveStatus => 'Live';

  @override
  String get offerScheduledStatus => 'Upcoming';

  @override
  String offerExpiredStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'other': 'Expired'});
    return '$_temp0';
  }

  @override
  String offerEndedStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'other': 'Ended'});
    return '$_temp0';
  }

  @override
  String offerRejectedStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'other': 'Refused'});
    return '$_temp0';
  }

  @override
  String percentOffLabel(String percent) {
    return '$percent% off';
  }

  @override
  String amountOffLabel(String amount) {
    return '$amount off';
  }

  @override
  String get offerDatesFact => 'Dates';

  @override
  String get offerUsesFact => 'Uses';

  @override
  String get offerAmountGivenFact => 'Discounts given';

  @override
  String get offerStartFact => 'Starts';

  @override
  String get offerEndFact => 'Ends';

  @override
  String campaignContent(int promotions, int coupons) {
    String _temp0 = intl.Intl.pluralLogic(
      promotions,
      locale: localeName,
      other: '$promotions offers',
      one: '$promotions offer',
      zero: 'No offer',
    );
    String _temp1 = intl.Intl.pluralLogic(
      coupons,
      locale: localeName,
      other: '$coupons coupons',
      one: '$coupons coupon',
      zero: 'no coupon',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get offerBudgetFact => 'Budget';

  @override
  String get noLimit => 'No limit';

  @override
  String get publishAction => 'Publish';

  @override
  String get pauseOfferAction => 'Pause';

  @override
  String get resumeOfferAction => 'Resume';

  @override
  String get removeOfferAction => 'Remove';

  @override
  String removeOfferQuestion(String name) {
    return 'Remove \"$name\"?';
  }

  @override
  String get removeOfferMessage =>
      'It leaves your list. Past orders and amounts already given are kept.';

  @override
  String get removeOfferHint =>
      'Swipe a finished offer left or right to remove it.';

  @override
  String get endOfferAction => 'End';

  @override
  String get editOfferAction => 'Edit';

  @override
  String get pauseCampaignHint => 'Stops all its offers and coupons';

  @override
  String endOfferQuestion(String name) {
    return 'End “$name”?';
  }

  @override
  String get endOfferMessage =>
      'This is final: your customers will no longer get it and you cannot undo it.';

  @override
  String get offerOnlineMessage => 'Live for your customers';

  @override
  String get offerPausedMessage => 'Paused';

  @override
  String get offerEndedMessage => 'Ended';

  @override
  String get offerDraftSavedMessage =>
      'Saved as a draft. Publish it when you are ready.';

  @override
  String get offerChangesSavedMessage => 'Changes saved';

  @override
  String get campaignCreatedMessage => 'Campaign created';

  @override
  String get offerRejectedReasonTitle => 'Refused by Naddina';

  @override
  String offerPausedByNaddina(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'coupon': 'coupon',
      'campaign': 'campaign',
      'other': 'offer',
    });
    return 'Naddina paused this $_temp0. Contact us to resume it.';
  }

  @override
  String get offerPausedByNaddinaError =>
      'Naddina paused this. Contact us to resume it.';

  @override
  String get offerStateChangedMessage =>
      'This changed in the meantime. Go back to the list to see the latest.';

  @override
  String get couponCodeTakenMessage =>
      'This code is already used. Choose another one.';

  @override
  String get offerDetailsSection => 'The essentials';

  @override
  String get offerDiscountSection => 'The discount';

  @override
  String get offerDatesSection => 'The dates';

  @override
  String get offerLimitsSection => 'More settings';

  @override
  String get offerNameLabel => 'Name customers see';

  @override
  String get offerNameHint => 'Lunch deal';

  @override
  String get offerDescriptionLabel => 'Description (optional)';

  @override
  String get offerDescriptionHint => 'Explain the offer in one sentence';

  @override
  String get couponCodeLabel => 'Code';

  @override
  String get couponCodeHint => 'BAMAKO10';

  @override
  String get couponCodeRule => '4 to 20 letters and digits, no spaces.';

  @override
  String get couponListedTitle => 'Show this code in the app';

  @override
  String get couponListedMessage => 'Otherwise, you share the code yourself.';

  @override
  String get campaignNameLabel => 'Campaign name';

  @override
  String get campaignNameHint => 'Ramadan';

  @override
  String get campaignObjectiveLabel => 'Goal (optional)';

  @override
  String get campaignObjectiveHint => 'Attract new customers';

  @override
  String get discountKindLabel => 'Kind of discount';

  @override
  String get percentageChoice => 'Percentage';

  @override
  String get fixedChoice => 'Fixed amount';

  @override
  String get percentageLabel => 'Percentage';

  @override
  String get discountAmountLabel => 'Amount of the discount';

  @override
  String get percentageTooHigh => '70% at most';

  @override
  String get amountAboveZero => 'The number must be above zero';

  @override
  String get maxDiscountLabel => 'Largest discount';

  @override
  String get minimumOrderLabel => 'Minimum order';

  @override
  String get noMinimum => 'No minimum';

  @override
  String get discountCostNote => 'The discount comes out of your sales.';

  @override
  String get audienceLabel => 'Who gets it';

  @override
  String get everyoneChoice => 'All customers';

  @override
  String get newCustomersChoice => 'New customers';

  @override
  String get scopeLabel => 'Where';

  @override
  String get everywhereChoice => 'All my addresses';

  @override
  String get someLocationsChoice => 'Some addresses';

  @override
  String get offerLocationsLabel => 'Addresses included';

  @override
  String get offerCampaignLabel => 'Campaign';

  @override
  String get noCampaignChoice => 'No campaign';

  @override
  String get currentCampaignChoice => 'Current campaign';

  @override
  String get campaignsUnavailable => 'Campaigns unavailable. Tap to try again.';

  @override
  String get offerStartLabel => 'Starts';

  @override
  String get offerEndLabel => 'Ends';

  @override
  String get offerEndsTooEarly => 'The end must be after the start';

  @override
  String get customerLimitLabel => 'Uses per customer';

  @override
  String get totalLimitLabel => 'Uses in total';

  @override
  String get offerBudgetLabel => 'Total budget';

  @override
  String get yesAnswer => 'Yes';

  @override
  String get noAnswer => 'No';

  @override
  String get closeRestaurantTitle =>
      'Close the restaurant and delete your account?';

  @override
  String get closeRestaurantExplanation =>
      'You are the owner, so this closes your restaurant. It leaves Naddina, every team account is removed, and your name, phone number, identity documents, contact details, logo and messages are permanently erased. Past orders stay in anonymous form for accounting. Enter your password to confirm. This cannot be undone.';

  @override
  String get leaveTeamExplanation =>
      'Your name, phone number and sign-in are permanently erased. The restaurant and the rest of its team are not affected. Enter your password to confirm. This cannot be undone.';

  @override
  String get closeRestaurantBlockedByOrders =>
      'You can\'t close the restaurant while orders are still in progress. Wait until they are delivered or cancelled, then try again.';

  @override
  String get closeRestaurantBlockedByBookings =>
      'You can\'t close the restaurant while bookings are pending or accepted. Resolve them first, then try again.';

  @override
  String get deleteUnregisteredAccountExplanation =>
      'Your phone number is permanently erased and what you entered for the registration is lost. You can register again later.';

  @override
  String get accountDeletedMessage => 'Your account is deleted.';

  @override
  String get accountAlreadyRegisteredMessage =>
      'This number already has a restaurant. Sign in to manage your account.';

  @override
  String get unknownCustomer => 'Customer';

  @override
  String orderForRecipient(String name) {
    return 'For $name';
  }

  @override
  String get deliveryAddressLabel => 'Delivery address';

  @override
  String dishCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dishes',
      one: '1 dish',
    );
    return '$_temp0';
  }

  @override
  String stillInKitchen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders are in the kitchen',
      one: '1 order is in the kitchen',
    );
    return '$_temp0';
  }

  @override
  String get todayTitle => 'Today';

  @override
  String get deliveredCaption => 'delivered';

  @override
  String get salesCaption => 'sales';

  @override
  String get averagePreparationCaption => 'cooking time';

  @override
  String get noBookingThatDayTitle => 'No bookings that day';

  @override
  String get noBookingThatDayMessage =>
      'A dot under a date marks a day with bookings.';

  @override
  String get busyHoursTitle => 'Guests per hour';

  @override
  String hourGuests(String time, String guests) {
    return 'At $time: $guests';
  }

  @override
  String hourGuestsOfSeats(String time, String guests, int seats) {
    return 'At $time: $guests for $seats places';
  }

  @override
  String get acceptBookingsLabel => 'Accept bookings';

  @override
  String get bookingButtonVisible => 'Customers see the \"Book\" button.';

  @override
  String get myTablesTitle => 'My tables';

  @override
  String get firstTablesHint => 'How many tables, and for how many guests';

  @override
  String tablesOf(int seats) {
    return 'Tables for $seats';
  }

  @override
  String tablesSummary(int tables, int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      tables,
      locale: localeName,
      other: '$tables tables',
      one: '1 table',
    );
    String _temp1 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: '$seats places',
      one: '1 place',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String tableLabel(int number) {
    return 'Table $number';
  }

  @override
  String placesCount(int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: '$seats places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get tableNumberLabel => 'Table number';

  @override
  String tableNumberLimits(int most) {
    return 'A number between 1 and $most';
  }

  @override
  String get tableSeatsLabel => 'Number of places';

  @override
  String get tableAreaLabel => 'Area (optional)';

  @override
  String get tableAreaHint => 'Terrace, upstairs…';

  @override
  String get tableSaved => 'Table saved';

  @override
  String get bookingRulesTitle => 'The rules';

  @override
  String hoursLong(int hours) {
    return '$hours h';
  }

  @override
  String hoursAndHalfLong(int hours) {
    return '$hours h 30';
  }

  @override
  String hoursBefore(int hours) {
    return '$hours h before';
  }

  @override
  String guestsAtMost(int guests) {
    return '$guests guests';
  }

  @override
  String get closedDaysTitle => 'Days without bookings';

  @override
  String get closedDaysHint => 'Customers cannot book on these days.';

  @override
  String get addClosedDayAction => 'Add a day';

  @override
  String get removeClosedDayAction => 'Remove this day';

  @override
  String get stepDone => 'Done';

  @override
  String get yourTablesStep => 'Your tables';

  @override
  String get noTablesNoBookings =>
      'Until your tables are saved, customers do not see the \"Book\" button.';

  @override
  String get guestExpected => 'Expected';

  @override
  String get guestArrived => 'Seated';

  @override
  String get guestLeft => 'Finished';

  @override
  String get guestDidNotCome => 'Did not come';

  @override
  String get guestArrivedAction => 'The customer arrived';

  @override
  String get guestDidNotComeAction => 'Did not come';

  @override
  String get freeTableAction => 'Free the table';

  @override
  String get correctAttendanceAction => 'Correct';

  @override
  String get attendanceLater =>
      'You can record the arrival from one hour before.';

  @override
  String get attendanceClosed => 'The day is over.';

  @override
  String get chooseTablesTitle => 'Choose the tables';

  @override
  String chosenPlaces(int seats, String guests) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: '$seats places',
      one: '1 place',
    );
    return '$_temp0 for $guests';
  }

  @override
  String get tableTaken => 'Taken';

  @override
  String get tableFactLabel => 'Table';

  @override
  String get withoutTable => 'No table';

  @override
  String get noFreeTable => 'No free table at that time';

  @override
  String get changeTableAction => 'Change';

  @override
  String get attendanceTooEarlyMessage => 'It is still too early for that.';

  @override
  String get attendanceDayOverMessage => 'The day of this booking is over.';

  @override
  String get tableTakenMessage =>
      'That table was just taken. Choose another one.';

  @override
  String get tablesTooSmallMessage =>
      'These tables are too small for the group.';

  @override
  String get unknownTableMessage => 'That table is no longer in use.';

  @override
  String get tableNumberTakenMessage =>
      'Another table already has this number.';

  @override
  String get tablesAlreadyStartedMessage => 'Your tables are already saved.';

  @override
  String get tableHasBookingsMessage =>
      'This table has upcoming bookings. Move them to another table first.';

  @override
  String get notificationBookingConfirmedTitle => 'A customer confirmed';

  @override
  String notificationBookingWhen(String when, String guests) {
    return '$when · $guests';
  }

  @override
  String get notificationBookingDayTitle => 'Today\'s bookings';

  @override
  String notificationBookingDayMessage(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bookings, the first $when',
      one: '1 booking, at $when',
    );
    return '$_temp0';
  }

  @override
  String get notificationBookingSoonTitle => 'Booking in one hour';

  @override
  String get notificationBookingAttendanceTitle => 'Has the customer arrived?';

  @override
  String get guestConfirmed => 'Confirmed';

  @override
  String get notificationBookingStillWaitingTitle =>
      'A booking awaits your answer';

  @override
  String get notificationBookingStillWaitingMessage =>
      'Answer the customer before the request closes.';

  @override
  String get addBookingAction => 'Add a booking';

  @override
  String get addedBookingHint =>
      'For a customer who calls or walks in. Naddina sends them no message. Their name and number are erased 30 days later.';

  @override
  String get guestNameLabel => 'Customer name';

  @override
  String get guestNameHint => 'Name';

  @override
  String get guestPhoneLabel => 'Customer phone';

  @override
  String get noBookingHours => 'The restaurant is closed that day.';

  @override
  String get bookingAddedMessage => 'Booking added';

  @override
  String get bookingAlreadyAddedMessage =>
      'This booking is already saved. Check the agenda.';

  @override
  String get guestNotTold => 'Naddina does not tell this customer. Call them.';

  @override
  String get cancellationReasonHint => 'Reason';

  @override
  String get guestDetailsErased => 'Name and number erased after 30 days';

  @override
  String get bookingSetupTitle => 'Booking settings';

  @override
  String get bookingsSwitchedOff => 'You closed bookings.';

  @override
  String get noHoursNoBookings =>
      'Add your opening hours: customers book within these hours.';

  @override
  String get customersCanBook => 'Your customers can book';

  @override
  String get customersCannotBook => 'Your customers cannot book';

  @override
  String get customersCannotBookYet => 'Your customers cannot book yet.';

  @override
  String get previewAction => 'Preview';

  @override
  String get seeAsCustomerAction => 'See it as a customer';

  @override
  String get customerViewNote =>
      'These are the day, time and number of guests your customers can choose. Nothing is booked here.';

  @override
  String get whatCustomersSeeTitle => 'What customers see now';

  @override
  String stepsLeft(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps steps left',
      one: 'One step left',
    );
    return '$_temp0';
  }

  @override
  String get yourHoursStep => 'Your opening hours';

  @override
  String daysOpenSummary(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Open $days days a week',
      one: 'Open 1 day a week',
      zero: 'No opening hours',
    );
    return '$_temp0';
  }

  @override
  String get bookableHoursTitle => 'When customers can book';

  @override
  String bookingRulesSummary(String visit, String notice, String guests) {
    return '$visit per table, $notice, $guests at most';
  }

  @override
  String get savedAtOnceNote => 'Each change is saved at once.';

  @override
  String get visitLengthQuestion => 'How long does a customer keep the table?';

  @override
  String visitExample(String time) {
    return 'Example: seated at 19:00, the table is free at $time.';
  }

  @override
  String get minNoticeQuestion => 'Until when can customers book?';

  @override
  String noticeExample(String time, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: ' two days before',
      one: ' the day before',
      zero: '',
    );
    return 'Example: for 19:00, book before $time$_temp0.';
  }

  @override
  String get largestPartyQuestion => 'The largest group you accept?';

  @override
  String get largestPartyNote => 'A larger group cannot book in the app.';

  @override
  String get unusedTablesTitle => 'Not used';

  @override
  String get firstTablesSaved => 'Your tables are saved';

  @override
  String get requestsCloseNote =>
      'A request closes by itself if you do not answer.';

  @override
  String get bookingRequestsTitle => 'Requests';

  @override
  String get soonOffersTitle => 'Soon';

  @override
  String get offlineOffersTitle => 'Not online';

  @override
  String get overOffersTitle => 'Finished';

  @override
  String get repeatOfferAction => 'Do it again';

  @override
  String get pauseReasonFact => 'Reason';

  @override
  String get offerSalesFact => 'Sales';

  @override
  String get offerNewCustomersFact => 'New customers';

  @override
  String promotionOrdersCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'orders',
      one: 'order',
    );
    return '$_temp0';
  }

  @override
  String promotionNewCustomersCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'new customers',
      one: 'new customer',
    );
    return '$_temp0';
  }

  @override
  String promotionSalesCaption(String currency) {
    return '$currency of sales';
  }

  @override
  String promotionGivenCaption(String currency) {
    return '$currency discounted';
  }

  @override
  String get offerScheduledMessage =>
      'Published. It starts on the date you chose.';

  @override
  String get publishedAtOnceNote =>
      'Published at once. You can stop it whenever you want.';

  @override
  String get occasionQuestion => 'What are you celebrating?';

  @override
  String get occasionRestaurantGroup => 'Your restaurant';

  @override
  String get occasionFeastGroup => 'Feasts';

  @override
  String get occasionMomentGroup => 'The right moment';

  @override
  String get openingOfferName => 'Opening offer';

  @override
  String get anniversaryOfferName => 'Our anniversary';

  @override
  String get occasionOpening => 'Opening';

  @override
  String get occasionOpeningHint => 'You have just arrived';

  @override
  String get occasionNewDish => 'New dish';

  @override
  String get occasionNewDishHint => 'Let people taste it';

  @override
  String get occasionNewAddress => 'New address';

  @override
  String get occasionNewAddressHint => 'Tell the neighbourhood';

  @override
  String get occasionAnniversary => 'Your anniversary';

  @override
  String get occasionAnniversaryHint => 'One more year';

  @override
  String get feastDateToConfirm => 'Date to be confirmed';

  @override
  String get occasionOtherFeast => 'Another feast';

  @override
  String get occasionOtherFeastHint => 'Christmas, Maouloud, Valentine\'s Day…';

  @override
  String get occasionQuietHours => 'Quiet hours';

  @override
  String get occasionQuietHoursHint => 'Fill the afternoon';

  @override
  String get occasionMatchNight => 'Match night';

  @override
  String get occasionMatchNightHint => 'Dishes to share';

  @override
  String get occasionFestival => 'Festival, concert';

  @override
  String get occasionFestivalHint => 'An event in town';

  @override
  String get occasionOther => 'Other';

  @override
  String get occasionOtherHint => 'Write the title';

  @override
  String get promotedDishesTitle => 'What is on offer?';

  @override
  String get wholeMenuChoice => 'Whole menu';

  @override
  String get groupsTab => 'Categories';

  @override
  String get dishesTab => 'Dishes';

  @override
  String wholeMenuNote(String dishes) {
    return 'The discount applies to the whole order. Your menu: $dishes.';
  }

  @override
  String get noGroupsNote => 'Your menu has no categories yet. Choose dishes.';

  @override
  String groupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String allDishesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dishes, all chosen',
      one: '1 dish, chosen',
    );
    return '$_temp0';
  }

  @override
  String someDishesChosen(int chosen, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      chosen,
      locale: localeName,
      other: '$chosen dishes',
      one: '1 dish',
    );
    return '$_temp0 of $total';
  }

  @override
  String continueWithDishes(String dishes) {
    return 'Continue with $dishes';
  }

  @override
  String showDishesAction(String group) {
    return 'Show the dishes of $group';
  }

  @override
  String get discountTitle => 'The discount';

  @override
  String get anotherPercentage => 'Other';

  @override
  String minusPercent(String percent) {
    return '-$percent%';
  }

  @override
  String discountExampleTitle(String dish, String price) {
    return 'For $dish at $price';
  }

  @override
  String get customerPaysFact => 'The customer pays';

  @override
  String get discountPaidByYouFact => 'The discount, paid by you';

  @override
  String get youReceiveFact => 'You receive';

  @override
  String recentlyRaisedNote(String dishes) {
    return 'Price raised less than 7 days ago: $dishes. Remove them or wait.';
  }

  @override
  String get promotedDishesFact => 'On offer';

  @override
  String get promotionHoursSection => 'Days and hours';

  @override
  String get everyDay => 'every day';

  @override
  String get wholeDayChoice => 'All day';

  @override
  String get chosenHoursChoice => 'Some hours';

  @override
  String fromDayToDay(String first, String last) {
    return '$first to $last';
  }

  @override
  String fromHourToHour(String from, String until) {
    return '$from to $until';
  }

  @override
  String get fromHourLabel => 'From';

  @override
  String get untilHourLabel => 'Until';

  @override
  String get sameHoursMessage => 'The two times must differ';

  @override
  String get chooseADayMessage => 'Choose at least one day.';

  @override
  String get oneFreeChoice => 'Buy 1, get 1 free';

  @override
  String get setMenuChoice => 'Set menu';

  @override
  String setMenuLabel(String price) {
    return 'Set menu at $price';
  }

  @override
  String get setMenuPriceLabel => 'Price of the menu';

  @override
  String get oneFreeNote =>
      'For two of the same dish, the cheaper one is free, options included.';

  @override
  String get setMenuNote =>
      'One of each chosen dish. The customer still pays for paid options.';

  @override
  String twoOfDish(String dish) {
    return '2 × $dish';
  }

  @override
  String get setMenuDishMissingMessage =>
      'A dish of this set menu is no longer on your menu.';

  @override
  String get setMenuNotCheaperMessage =>
      'The set menu must cost less than its dishes bought separately.';

  @override
  String get discountTooHighMessage =>
      'The discount cannot exceed 70% of the price of a dish.';

  @override
  String get promotionWithoutDishMessage =>
      'There is no dish in this promotion.';

  @override
  String get priceRaisedRecentlyMessage =>
      'The price of a dish was raised less than 7 days ago. Remove it or wait.';

  @override
  String get dishInPromotionMessage =>
      'This dish is on offer. End the promotion before raising its price.';

  @override
  String get notificationOfferPausedTitle => 'Offer paused';

  @override
  String notificationOfferPausedMessage(String offer) {
    return 'Naddina paused \"$offer\".';
  }

  @override
  String get toAnswerTitle => 'To answer';

  @override
  String firstOfRequests(int count) {
    return '1 of $count';
  }

  @override
  String acceptAt(String tables) {
    return 'Accept, $tables';
  }

  @override
  String get freeTablesLabel => 'Free tables';

  @override
  String get middayTitle => 'Daytime';

  @override
  String get eveningTitle => 'Evening';

  @override
  String bookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bookings',
      one: '1 booking',
    );
    return '$_temp0';
  }

  @override
  String visitNumber(int visit) {
    return 'Visit $visit with you';
  }

  @override
  String get changeTableTitle => 'Change the table';

  @override
  String get currentTable => 'Current';

  @override
  String get otherTables => 'Other tables';

  @override
  String get guestToldOfChange => 'The customer will be told of the change.';

  @override
  String get wordForGuestHint => 'Add a word (optional)';

  @override
  String seatAt(String tables) {
    return 'Seat $tables';
  }

  @override
  String dishesToPrepare(String time) {
    return 'To prepare for $time';
  }

  @override
  String get collectOnSite => 'To collect on site';

  @override
  String get tablesAndCodesTitle => 'Tables and QR codes';

  @override
  String get unusedTablesHint =>
      'They are no longer offered to customers and their QR code does not work.';

  @override
  String get printCodesTitle => 'Print the QR codes';

  @override
  String get addTablesTitle => 'Add tables';

  @override
  String get whichNumbersTitle => 'Which numbers?';

  @override
  String get fromTableLabel => 'From table';

  @override
  String get toTableLabel => 'To table';

  @override
  String tableRangeLimits(int highest, int most) {
    return 'Numbers from 1 to $highest, at most $most tables at once.';
  }

  @override
  String newTablesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new tables.',
      one: '1 new table.',
      zero: 'These tables already exist.',
    );
    return '$_temp0';
  }

  @override
  String get existingTablesKeepCode =>
      'Tables you already have keep their QR code.';

  @override
  String get seatsPerTableTitle => 'How many seats per table?';

  @override
  String get changeTableLaterNote => 'You can change a table later.';

  @override
  String get tablesAreaTitle => 'Where are they?';

  @override
  String get areaRoom => 'Dining room';

  @override
  String get areaTerrace => 'Terrace';

  @override
  String get oneCodePerTableTitle => 'One QR code for each table';

  @override
  String createTablesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create $count tables and their QR codes',
      one: 'Create the table and its QR code',
      zero: 'Create the tables',
    );
    return '$_temp0';
  }

  @override
  String tablesCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tables created',
      one: '1 table created',
    );
    return '$_temp0';
  }

  @override
  String get tableNumbersTakenMessage => 'All these numbers are already used.';

  @override
  String tablesChosen(int chosen, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$chosen of $total tables',
      one: '$chosen of 1 table',
    );
    return '$_temp0';
  }

  @override
  String get chooseAllAction => 'Choose all';

  @override
  String get chooseNoneAction => 'Choose none';

  @override
  String get cardSizeTitle => 'Card size';

  @override
  String get cardSizeLarge => 'Large';

  @override
  String get cardSizeMedium => 'Medium';

  @override
  String get cardSizeSmall => 'Small';

  @override
  String cardsPerPage(int count) {
    return '$count per page';
  }

  @override
  String seePagesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See the $count pages',
      one: 'See the page',
      zero: 'Choose tables',
    );
    return '$_temp0';
  }

  @override
  String get cardsPreviewTitle => 'Preview';

  @override
  String a4Pages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count A4 pages.',
      one: '1 A4 page.',
    );
    return '$_temp0';
  }

  @override
  String get cutNote => 'Cut along the dashed lines.';

  @override
  String get cardsFileName => 'Table QR codes';

  @override
  String get sharePdfAction => 'Share the PDF';

  @override
  String get printAction => 'Print';

  @override
  String get printFailedMessage =>
      'That did not work. Try again, or share the PDF to print it elsewhere.';

  @override
  String get previewFailedMessage =>
      'Preview unavailable. You can still print or share.';

  @override
  String get printCardAction => 'Print the card';

  @override
  String get replaceCodeAction => 'Change the QR code';

  @override
  String replaceCodeTitle(int number) {
    return 'Change the QR code of table $number?';
  }

  @override
  String get replaceCodeMessage =>
      'The old one stops working at once. Print the new card and throw the old one away.';

  @override
  String get replaceCodeConfirm => 'Change';

  @override
  String codeReplaced(int number) {
    return 'New QR code for table $number. Print its card.';
  }

  @override
  String get saveCodesAction => 'Save to my photos';

  @override
  String codesSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pictures saved to your photos.',
      one: 'Picture saved to your photos.',
    );
    return '$_temp0';
  }

  @override
  String get codesNotSaved =>
      'Could not save. Allow access to your photos, then try again.';

  @override
  String get manageBookingsTitle => 'Manage bookings';

  @override
  String get bookingSettingsTile => 'Settings';

  @override
  String get orderHistoryTile => 'Order history';

  @override
  String get tapTableHint =>
      'Tap a table for its QR code, to change it or stop using it.';

  @override
  String get editTableAction => 'Change the table';

  @override
  String get stopTableAction => 'Stop using it';

  @override
  String get useTableAction => 'Use this table';

  @override
  String get previousDayAction => 'Previous day';

  @override
  String get nextDayAction => 'Next day';

  @override
  String nextBookedDay(String day) {
    return 'Next day with bookings: $day';
  }

  @override
  String get roomTitle => 'Room';

  @override
  String get receivedNow => 'Received just now';

  @override
  String get refuseOrderAction => 'Decline the order';

  @override
  String get servedAction => 'Served at the table';

  @override
  String get orderServedMessage => 'Order served';

  @override
  String get tableOrderRefusedMessage =>
      'Order declined. The customer is told.';

  @override
  String get tableOrderCancelledMessage =>
      'Order cancelled. The customer is told.';

  @override
  String get tablesRequiredMessage => 'Add a table first.';

  @override
  String get tableInUseMessage => 'A customer is at this table. Free it first.';

  @override
  String get tableOrderInProgressMessage =>
      'An order is still in progress at this table.';

  @override
  String get tablePaymentInProgressMessage =>
      'The customer is paying in the app.';

  @override
  String get tableCashDueMessage =>
      'There is still cash to collect at this table.';

  @override
  String get cashDueChangedMessage =>
      'The amount just changed. Check it with the customer.';

  @override
  String get cashAlreadyCollectedMessage => 'This cash is already collected.';

  @override
  String get tableChangedMessage =>
      'This table just changed. The screen is up to date.';

  @override
  String get freeTablesTitle => 'Free tables';

  @override
  String get tableToConfirm => 'To confirm';

  @override
  String get tableCooking => 'In the kitchen';

  @override
  String get tableToCollect => 'Served';

  @override
  String get tableReadyToFree => 'Ready to free';

  @override
  String get tablesTakenCaption => 'Tables taken';

  @override
  String get cashToCollectCaption => 'Cash to collect';

  @override
  String get tableOrderingLabel => 'Order at the table';

  @override
  String get tableOrderingOnNote => 'Customers scan the QR code and order.';

  @override
  String get tableOrderingOffNote =>
      'Customers see the menu but cannot order at the table.';

  @override
  String get staffCashLabel => 'Staff can collect cash';

  @override
  String get staffCashNote => 'The owner and managers can always collect cash.';

  @override
  String get noRoomTablesTitle => 'No table';

  @override
  String get noRoomTablesMessage =>
      'Add your tables so customers can order on site.';

  @override
  String get closedVisitsTitle => 'Ended visits';

  @override
  String get allVisitsFilter => 'All';

  @override
  String get leftUnpaidLabel => 'Left without paying';

  @override
  String get noClosedVisitsTitle => 'No visit';

  @override
  String get noClosedVisitsMessage => 'Freed tables appear here.';

  @override
  String get customerGivesLabel => 'The customer gives you';

  @override
  String get otherAmount => 'Other';

  @override
  String get amountGivenLabel => 'Amount given';

  @override
  String get amountGivenHint => 'Amount in FCFA';

  @override
  String get changeLabel => 'Change to give back';

  @override
  String get missingAmountLabel => 'Missing';

  @override
  String get cashReceivedAction => 'I received the cash';

  @override
  String get notYetAction => 'Not yet';

  @override
  String get cashCollectedMessage => 'Cash collected';

  @override
  String get cashReceivedTitle => 'Cash received';

  @override
  String get correctCashMessage =>
      'The amount becomes due again. This correction stays visible.';

  @override
  String get correctCashAction => 'Correct';

  @override
  String get cashCorrectedMessage => 'Collection corrected';

  @override
  String get visitEndedFact => 'Table freed';

  @override
  String get freeTableMessage => 'The customer can no longer add dishes.';

  @override
  String get collectCashAction => 'Collect cash';

  @override
  String get cashKeptLabel => 'Cash collected';

  @override
  String get cashCorrectedFact => 'Corrected';

  @override
  String get cashReportNote =>
      'You already have this money. It is not part of your Naddina balance.';

  @override
  String receivedAgo(int minutes) {
    return 'Received $minutes min ago';
  }

  @override
  String refuseTableTitle(int number) {
    return 'Table $number, why?';
  }

  @override
  String stillToCollect(String amount) {
    return 'To collect: $amount';
  }

  @override
  String cashSheetTitle(int number) {
    return 'Table $number, to collect';
  }

  @override
  String correctCashTitle(String amount) {
    return 'Correct $amount?';
  }

  @override
  String cashCancelledNote(String reason) {
    return 'Cancelled: $reason';
  }

  @override
  String visitSummary(String guests, String time) {
    return '$guests, since $time';
  }

  @override
  String freeTableTitle(int number) {
    return 'Free table $number?';
  }

  @override
  String tableFreedMessage(int number) {
    return 'Table $number freed';
  }

  @override
  String leftUnpaidTitle(int number) {
    return 'Table $number, left without paying?';
  }

  @override
  String leftUnpaidMessage(String amount) {
    return '$amount will not be collected. Say why.';
  }

  @override
  String notificationTableCashAskedTitle(String number) {
    return 'Table $number wants to pay in cash';
  }

  @override
  String get notificationTableCashAskedMessage =>
      'Go and collect at the table.';

  @override
  String notificationTableBillPaidTitle(String number) {
    return 'Table $number has paid';
  }

  @override
  String get notificationTableBillPaidMessage => 'Paid in the app.';

  @override
  String get callsWaiterLabel => 'Calling the waiter';

  @override
  String get answerCallAction => 'On my way';

  @override
  String get waiterComingMessage => 'The customer knows the waiter is coming';

  @override
  String removePersonTitle(String name) {
    return 'Remove $name from the table?';
  }

  @override
  String get removePersonMessage =>
      'This person will no longer see this table.';

  @override
  String get removePersonAction => 'Remove';

  @override
  String get collectWholeTableAction => 'Collect for the whole table';

  @override
  String get collectFromOneAction => 'Collect from one person';

  @override
  String cashSheetPersonTitle(String name) {
    return '$name, to collect';
  }

  @override
  String get tableFullMessage => 'This table is full.';

  @override
  String notificationTableJoinAskedTitle(String number) {
    return 'Table $number, someone wants to join';
  }

  @override
  String get notificationTableJoinAskedMessage =>
      'Open the table to accept or decline.';

  @override
  String notificationTableWaiterCalledTitle(String number) {
    return 'Table $number is calling the waiter';
  }

  @override
  String get tableWantsToPayCash => 'Wants to pay in cash';

  @override
  String get tablePayingInApp => 'Paying in the app';

  @override
  String notificationNewTableOrderTitle(String number) {
    return 'New order, table $number';
  }

  @override
  String notificationTableOrderCancelledTitle(String number) {
    return 'Table $number, order cancelled';
  }

  @override
  String notificationTableOrderUnansweredTitle(String number) {
    return 'Table $number, unanswered order';
  }

  @override
  String waitingForTable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people are waiting for a table that day.',
      one: '1 person is waiting for a table that day.',
    );
    return '$_temp0';
  }

  @override
  String get partyRequestsTitle => 'Party requests';

  @override
  String get partyRequestTitle => 'Party request';

  @override
  String get partyProposed => 'Waiting for the customer';

  @override
  String get partyAccepted => 'Accepted';

  @override
  String get partyDeclined => 'Declined';

  @override
  String get partyCancelled => 'Cancelled by the customer';

  @override
  String get partyExpired => 'No answer';

  @override
  String get yourProposalTitle => 'Your proposal';

  @override
  String get wholeAddressHint => 'No other booking at that time';

  @override
  String get optionalPriceHint => 'In FCFA, if you wish';

  @override
  String get includedLabel => 'What is included';

  @override
  String get includedHint => 'Dishes, drinks, decoration…';

  @override
  String get proposalNote =>
      'The customer has 3 days to answer. The tables are kept once they accept. They pay at the restaurant.';

  @override
  String get sendProposalAction => 'Send the proposal';

  @override
  String get proposalSentMessage => 'Proposal sent to the customer';

  @override
  String get declinePartyTitle => 'Decline this party?';

  @override
  String get keepRequestAction => 'Keep the request';

  @override
  String get partyDeclinedMessage => 'Request declined';

  @override
  String get partyNoLongerOpenMessage => 'This request is no longer open.';

  @override
  String get partyIsNotEditableMessage =>
      'This booking comes from an accepted party.';

  @override
  String get bookingClosedMessage => 'The restaurant is closed at that time.';

  @override
  String get extrasTitle => 'Extras for parties';

  @override
  String extrasNote(int count) {
    return 'Cake, decoration, music… The customer picks them when booking and pays you on site. $count at most.';
  }

  @override
  String extrasSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count extras',
      one: '1 extra',
      zero: 'No extras',
    );
    return '$_temp0';
  }

  @override
  String get addExtraAction => 'Add an extra';

  @override
  String get removeExtraAction => 'Remove';

  @override
  String get extraNameLabel => 'Name';

  @override
  String get extraNameHint => 'Cake, decoration…';

  @override
  String get extraPriceLabel => 'Price in FCFA';

  @override
  String get extraPriceHint => 'Leave empty if free';

  @override
  String get extraDaysAheadLabel => 'Days ahead';

  @override
  String get extrasSavedMessage => 'Extras saved';

  @override
  String get notificationPartyRequestedTitle => 'Party request';

  @override
  String get notificationPartyRequestedMessage =>
      'A customer wants to hold a party at your place. Send them a proposal.';

  @override
  String get notificationPartyStillWaitingTitle =>
      'A party is waiting for your answer';

  @override
  String get notificationPartyStillWaitingMessage =>
      'The request closes 3 days after it was sent.';

  @override
  String get notificationPartyAcceptedTitle => 'Party confirmed';

  @override
  String get notificationPartyAcceptedMessage =>
      'The customer accepted your proposal. The tables are kept.';

  @override
  String get notificationPartyCancelledTitle => 'Party cancelled';

  @override
  String get notificationPartyCancelledMessage =>
      'The customer gave up their request.';

  @override
  String get loyaltyTitle => 'Loyalty card';

  @override
  String get yourCardTitle => 'Your card';

  @override
  String get cardActiveLabel => 'Card active';

  @override
  String get cardActiveHint => 'Your customers get it on their first visit.';

  @override
  String get cardRulesTitle => 'The rules';

  @override
  String get visitsForGiftLabel => 'Visits for a gift';

  @override
  String visitsCount(int visits) {
    String _temp0 = intl.Intl.pluralLogic(
      visits,
      locale: localeName,
      other: '$visits visits',
      one: '1 visit',
    );
    return '$_temp0';
  }

  @override
  String get minimumAmountLabel => 'Minimum amount';

  @override
  String get noMinimumAmount => 'No minimum';

  @override
  String get giftDishLabel => 'Free dish';

  @override
  String get chooseDishValue => 'Choose a dish';

  @override
  String get giftCostNote =>
      'You pay for the free dish. It is valid for 60 days.';

  @override
  String get startedCardsNote => 'Cards already started keep their rules.';

  @override
  String get openCardsLabel => 'Cards in progress';

  @override
  String get giftsGivenLabel => 'Gifts given';

  @override
  String get cardSavedMessage => 'Loyalty card saved';

  @override
  String get dishIsAGiftMessage =>
      'This dish is the gift of your loyalty card. A manager must first choose another dish.';

  @override
  String get giftDishNotOnSaleMessage =>
      'This dish is not on sale. Choose another one.';

  @override
  String get giftDishCheaperMessage =>
      'Choose a dish at the same price or higher.';

  @override
  String get giftGoneMessage => 'This gift is no longer available.';

  @override
  String get replaceGiftTitle => 'This dish is your loyalty gift';

  @override
  String get replaceGiftMessage =>
      'Before removing it, choose another dish at the same price or higher. Gifts already won will be for that dish.';

  @override
  String get noGiftReplacementMessage =>
      'No other dish on sale is at the same price or higher.';

  @override
  String get tableGiftsTitle => 'Loyalty gifts';

  @override
  String get giveGiftAction => 'Give';

  @override
  String giveGiftQuestion(String dish) {
    return 'Give $dish?';
  }

  @override
  String giveGiftMessage(String name) {
    return 'The dish is not added to the bill. $name\'s gift will be used.';
  }

  @override
  String get giftGivenMessage => 'Gift given';

  @override
  String get myCustomersTitle => 'My customers';

  @override
  String get regularsTab => 'Regulars';

  @override
  String get everyoneTab => 'All';

  @override
  String regularsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regulars',
      one: '1 regular',
    );
    return '$_temp0';
  }

  @override
  String get regularsRule => '3 visits or more in 90 days';

  @override
  String customersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
    );
    return '$_temp0';
  }

  @override
  String get customersRule => 'Over the last 12 months';

  @override
  String customerVisitsLine(String visits, String when) {
    return '$visits, the last $when';
  }

  @override
  String get visitToday => 'today';

  @override
  String get visitYesterday => 'yesterday';

  @override
  String visitOnDay(String day) {
    return 'on $day';
  }

  @override
  String get giftReadyTag => 'Gift ready';

  @override
  String get noRegularsTitle => 'No regulars yet';

  @override
  String get noRegularsMessage =>
      'A customer becomes a regular after 3 paid visits in 90 days.';

  @override
  String get noCustomersTitle => 'No customers yet';

  @override
  String get noCustomersMessage =>
      'Your customers appear here after their first paid visit.';

  @override
  String get customerYearTitle => 'With you, in 12 months';

  @override
  String get deliveriesLabel => 'Deliveries';

  @override
  String get tableVisitsLabel => 'At the table';

  @override
  String get lastVisitFact => 'Last visit';

  @override
  String get favouriteDishFact => 'Favourite dish';

  @override
  String get missedBookingsFact => 'Missed bookings';

  @override
  String stampsCount(int visits, int needed) {
    return '$visits of $needed';
  }

  @override
  String get bookingFiguresTile => 'Bookings report';

  @override
  String get peopleReceivedLabel => 'People received';

  @override
  String get roomFilledLabel => 'Room filled';

  @override
  String get bookingOutcomesTitle => 'What became of the bookings';

  @override
  String get arrivedBookingsLabel => 'Came';

  @override
  String get cancelledBookingsLabel => 'Cancelled';

  @override
  String get missedBookingsLabel => 'Did not come';

  @override
  String get peopleByWeekdayTitle => 'People by day';

  @override
  String weekdayPeopleLine(String day, int people) {
    String _temp0 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people people',
      one: '1 person',
    );
    return '$day: $_temp0';
  }

  @override
  String get noBookingFiguresTitle => 'No bookings in this period';

  @override
  String get noBookingFiguresMessage =>
      'The report appears after your first bookings.';

  @override
  String get roomFilledNote =>
      'Room filled: at the busiest moment of each day, on average.';

  @override
  String get salesByChannelTitle => 'Delivery and at the table';

  @override
  String get deliveryChannel => 'Delivery';

  @override
  String get tableChannel => 'At the table';

  @override
  String get customersTitle => 'Your customers';

  @override
  String get newCustomersLabel => 'New';

  @override
  String get returningCustomersLabel => 'Returning';
}
