enum VendorPermission {
  orderRead('ORDER_READ'),
  orderUpdate('ORDER_UPDATE'),
  locationRead('LOCATION_READ'),
  locationManage('LOCATION_MANAGE'),
  menuUpdate('MENU_UPDATE'),
  menuAvailability('MENU_AVAILABILITY'),
  profileUpdate('PROFILE_UPDATE'),
  staffRead('STAFF_READ'),
  staffManage('STAFF_MANAGE'),
  staffRoleAssign('STAFF_ROLE_ASSIGN'),
  financeRead('FINANCE_READ'),
  cashCollect('CASH_COLLECT'),
  bookingRead('BOOKING_READ'),
  bookingUpdate('BOOKING_UPDATE'),
  reviewRead('REVIEW_READ'),
  reviewRespond('REVIEW_RESPOND'),
  promotionRead('PROMOTION_READ'),
  promotionManage('PROMOTION_MANAGE'),
  customerRead('CUSTOMER_READ');

  const VendorPermission(this.apiName);

  static Set<VendorPermission> known(List<dynamic> names) =>
      values.where((permission) => names.contains(permission.apiName)).toSet();

  final String apiName;
}
