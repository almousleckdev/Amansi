enum VendorPermission {
  orderUpdate('ORDER_UPDATE'),
  locationManage('LOCATION_MANAGE');

  const VendorPermission(this.apiName);

  static Set<VendorPermission> known(List<dynamic> names) =>
      values.where((permission) => names.contains(permission.apiName)).toSet();

  final String apiName;
}
