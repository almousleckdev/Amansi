Map<String, dynamic> moneyJson(int amount) => {'amountMinorUnits': amount, 'currency': 'XOF'};

Map<String, dynamic> legJson({int meters = 2400, int minutes = 12}) => {'distanceMeters': meters, 'minutes': minutes};

Map<String, dynamic> pickupJson() => {
  'name': 'Le Jardin – Restaurant',
  'address': 'Avenue de l\'Indépendance, Bamako',
  'phoneNumber': '+22370000001',
  'latitude': 12.6392,
  'longitude': -8.0029,
};

Map<String, dynamic> dropoffJson({String? note = 'Appeler avant d\'arriver.'}) => {
  'landmark': 'blue gate',
  'address': 'Quartier Sebenikoro, Bamako',
  'note': note,
  'recipientName': 'M. Diallo',
  'recipientPhone': '+22370000002',
  'latitude': 12.67,
  'longitude': -7.99,
};

Map<String, dynamic> presenceJson({
  String availability = 'ONLINE_AVAILABLE',
  bool reachable = true,
  bool withPosition = true,
}) => {
  'availability': availability,
  'reachable': reachable,
  'position': withPosition ? {'latitude': 12.64, 'longitude': -8.0, 'reportedAt': '2026-09-26T12:00:00Z'} : null,
};

Map<String, dynamic> offerJson({String id = 'offer-1', String expiresAt = '2026-09-26T12:00:48Z'}) => {
  'id': id,
  'expiresAt': expiresAt,
  'deliveryId': 'delivery-1',
  'orderReference': 'AMS-4587ABCD',
  'pickup': pickupJson(),
  'dropoff': dropoffJson(),
  'itemCount': 3,
  'deliveryFee': moneyJson(2000),
  'driverEarning': moneyJson(1850),
  'toPickup': legJson(),
  'delivery': legJson(meters: 4800, minutes: 18),
};

Map<String, dynamic> deliveryJson({
  String status = 'ASSIGNED',
  String? note = 'Appeler avant d\'arriver.',
  String? restaurantLogoUrl,
  String? customerPhotoUrl,
}) => {
  'id': 'delivery-1',
  'orderId': 'order-1',
  'orderReference': 'AMS-4587ABCD',
  'status': status,
  'itemCount': 3,
  'pickup': pickupJson(),
  'dropoff': dropoffJson(note: note),
  'deliveryFee': moneyJson(2000),
  'driverEarning': moneyJson(1850),
  'remaining': legJson(meters: 2400, minutes: 10),
  'delivery': legJson(meters: 4800, minutes: 18),
  'reachedAt': {'ASSIGNED': '2026-09-26T12:00:00Z'},
  'restaurantLogoUrl': restaurantLogoUrl,
  'customerPhotoUrl': customerPhotoUrl,
};

Map<String, dynamic> historyEntryJson({
  String outcome = 'DELIVERED',
  String reference = 'AMS-4586EFGH',
  String? reason,
}) => {
  'deliveryId': 'delivery-$reference',
  'orderReference': reference,
  'outcome': outcome,
  'releaseReason': reason,
  'pickupName': 'Chez Fatou – Café',
  'dropoffLandmark': 'blue gate',
  'itemCount': 2,
  'driverEarning': moneyJson(1850),
  'delivery': legJson(meters: 3200, minutes: 15),
  'assignedAt': '2026-09-26T11:50:00Z',
  'endedAt': '2026-09-26T12:10:00Z',
};

Map<String, dynamic> historyPageJson(List<Map<String, dynamic>> items, {int page = 0, int size = 20, int? total}) => {
  'items': items,
  'page': page,
  'size': size,
  'total': total ?? items.length,
};

Map<String, dynamic> daySummaryJson({int deliveries = 3, int earning = 7500, int onlineSeconds = 9900}) => {
  'deliveries': deliveries,
  'earning': moneyJson(earning),
  'onlineSeconds': onlineSeconds,
};

Map<String, dynamic> earningsSummaryJson({
  int deliveries = 3,
  int earning = 7500,
  int tips = 0,
  int available = 12350,
  int pending = 3850,
  int paidOut = 0,
  int minimum = 1000,
}) => {
  'deliveries': deliveries,
  'earning': moneyJson(earning),
  'tips': moneyJson(tips),
  'available': moneyJson(available),
  'pending': moneyJson(pending),
  'paidOut': moneyJson(paidOut),
  'minimumWithdrawal': moneyJson(minimum),
};

Map<String, dynamic> transactionJson({
  String kind = 'EARNING',
  String reference = 'AMS-4586EFGH',
  int amount = 2000,
  String? status,
  String at = '2026-09-26T12:10:00Z',
}) => {
  'id': 'tx-$reference-$kind',
  'kind': kind,
  'reference': reference,
  'amount': moneyJson(amount),
  'withdrawalStatus': status,
  'occurredAt': at,
};

Map<String, dynamic> transactionPageJson(List<Map<String, dynamic>> items, {int page = 0, int size = 20, int? total}) =>
    {'items': items, 'page': page, 'size': size, 'total': total ?? items.length};

Map<String, dynamic> payoutAccountJson({String reference = 'moussa.diarra@email.com'}) => {
  'provider': 'STRIPE_TEST',
  'accountReference': reference,
  'updatedAt': '2026-09-26T11:00:00Z',
};

Map<String, dynamic> driverMeJson({
  String status = 'APPROVED',
  String availability = 'ONLINE_AVAILABLE',
  bool withVehicle = true,
}) => {
  'id': 'driver-1',
  'phoneNumber': '+22376123456',
  'firstName': 'Moussa',
  'lastName': 'Diarra',
  'status': status,
  'availability': availability,
  'vehicleType': withVehicle ? 'CAR' : null,
  'plateNumber': withVehicle ? 'BL 1234 MD' : null,
  'vehicleColor': null,
  'profilePhotoUrl': null,
};

Map<String, dynamic> notificationJson({
  String type = 'NEW_DELIVERY_OFFER',
  Map<String, String> params = const {'pickupName': 'Le Jardin', 'distanceMeters': '2400'},
  bool read = false,
  String at = '2026-09-26T11:55:00Z',
  String id = 'n-1',
}) => {'id': id, 'type': type, 'params': params, 'createdAt': at, 'read': read};

Map<String, dynamic> notificationPageJson(
  List<Map<String, dynamic>> items, {
  int page = 0,
  int size = 20,
  int? total,
}) => {'items': items, 'page': page, 'size': size, 'total': total ?? items.length};
