enum DeliveryStatus {
  unassigned('UNASSIGNED'),
  assigned('ASSIGNED'),
  enRouteToVendor('EN_ROUTE_TO_VENDOR'),
  arrivedAtVendor('ARRIVED_AT_VENDOR'),
  pickedUp('PICKED_UP'),
  enRouteToCustomer('EN_ROUTE_TO_CUSTOMER'),
  arrivedAtCustomer('ARRIVED_AT_CUSTOMER'),
  delivered('DELIVERED'),
  dispatchFailed('DISPATCH_FAILED'),
  cancelled('CANCELLED');

  const DeliveryStatus(this.apiValue);

  final String apiValue;

  static DeliveryStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);

  bool get headsToCustomer => index >= pickedUp.index && index <= delivered.index;

  bool get canBeGivenUp => this == assigned || this == enRouteToVendor || this == arrivedAtVendor;
}
