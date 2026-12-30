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
  String get signInDescription => 'Sign in with the number of your restaurant account.';

  @override
  String get newPartnerTitle => 'Not a partner yet?';

  @override
  String get newPartnerMessage => 'Register your restaurant here in a few minutes.';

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
  String get firstPasswordDescription => 'You are using a temporary password. Set your own to continue.';

  @override
  String get newPasswordUnchanged => 'Choose a password different from the current one';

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
  String get finalDecisionMessage => 'This decision is final. Contact us if you think this is a mistake.';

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
  String get passwordNotSetMessage => 'This account has no password yet. Sign in with a code.';

  @override
  String get newOrdersTab => 'New';

  @override
  String kitchenTab(int count) {
    return 'In the kitchen $count';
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
  String get historyEmptyMessage => 'Delivered, refused and cancelled orders stay here.';

  @override
  String get newOrderAlertTitle => 'New order';

  @override
  String get newOrderAlertMessage => 'You received a new order.';

  @override
  String get notificationsBlockedMessage =>
      'Notifications are blocked, so orders do not ring. Allow them in the phone settings.';

  @override
  String get ordersOutdatedMessage => 'Connection lost. New orders are not showing.';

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
  String get orderCancelledMessage => 'Order cancelled, the customer is refunded';

  @override
  String get orderChangedMessage => 'This order has just changed. The screen is up to date.';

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
  String get refundNotice => 'The customer sees your reason and is refunded in full.';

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
  String get riderNotAssignedMessage => 'The rider appears here as soon as one accepts the delivery.';

  @override
  String get riderUnavailableMessage => 'The rider cannot be shown right now.';

  @override
  String get riderPositionStale => 'The rider\'s position is not updating at the moment.';

  @override
  String get registrationPhoneMessage => 'Let\'s check your number first. You will use it to sign in.';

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
  String get categoriesUnavailable => 'Categories unavailable. Tap to try again.';

  @override
  String get otherCategoriesTitle => 'You also offer (optional)';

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
  String get typeFreshMarket => 'Fresh market (butcher, fishmonger, greengrocer)';

  @override
  String get typeFloristGiftShop => 'Florist or gift shop';

  @override
  String get typeOther => 'Other';

  @override
  String get addressSectionTitle => 'Address and hours';

  @override
  String get locationNameHint => 'Location name (e.g. Badalabougou)';

  @override
  String get positionHint => 'Position on the map';

  @override
  String get positionTitle => 'Restaurant position';

  @override
  String get positionChosen => 'Position chosen';

  @override
  String get addressHint => 'Street, door or landmark';

  @override
  String get cityHint => 'City';

  @override
  String get provinceHint => 'Region';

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
  String get filesTooLargeMessage => 'Your files are over 14 MB in total. Choose a lighter file.';

  @override
  String get continueAction => 'Continue';

  @override
  String get registrationPasswordTitle => 'Choose your password';

  @override
  String get registrationPasswordMessage => 'You will use it to sign in on this phone and on your computer.';

  @override
  String get sendApplicationAction => 'Send my application';

  @override
  String get addressNotSavedMessage => 'Your application was sent, but the address could not be saved. Try again.';

  @override
  String get retryAddressAction => 'Save the address';

  @override
  String get registrationExpiredMessage => 'Your verification has expired. Start again with your number.';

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
  String get menuEmptyMessage => 'Add your first dish to start receiving orders.';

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
  String get dishDescriptionHint => 'E.g. Marinated chicken, onions, white rice';

  @override
  String get dishCategoryLabel => 'Category';

  @override
  String get dishCategoryHint => 'Choose a category';

  @override
  String get dishSectionsLabel => 'Sections of your menu (optional)';

  @override
  String get dishChoicesTitle => 'Options';

  @override
  String get dishChoicesMessage => 'Size, side, extras: what the customer chooses with this dish.';

  @override
  String get dishChoicesAfterSaving => 'Save the dish first. You can then add a size, a side or extras.';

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
  String get choiceOptionsMessage => 'Enter an extra price if the choice costs more. Leave it empty if it is included.';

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
  String get removeChoiceMessage => 'Customers can no longer choose it with this dish.';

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
}
