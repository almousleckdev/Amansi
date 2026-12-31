import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:vendor_app/features/orders/data/order_customer.dart';
import 'package:vendor_app/features/orders/data/order_line.dart';
import 'package:vendor_app/features/orders/data/order_recipient.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/data/vendor_order.dart';

final noon = DateTime(2026, 12, 29, 12);

MoneyDto cfa(int amount) => MoneyDto(amountMinorUnits: amount, currency: 'XOF');

VendorOrder testOrder(
  String code, {
  OrderStatus status = OrderStatus.placed,
  Duration paidAgo = const Duration(minutes: 2),
  Duration? acceptedAgo,
  int preparationMinutes = 20,
  Duration readyAgo = const Duration(minutes: 2),
  DateTime? deliveredAt,
  String locationName = 'Badalabougou',
  String? note,
  String? statusReason,
  bool expediteRequested = false,
  OrderCustomer? customer,
  OrderRecipient recipient = const OrderRecipient(address: 'Près du pont'),
}) {
  final paidAt = noon.subtract(paidAgo);
  final accepted = {
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.readyForPickup,
    OrderStatus.delivered,
  }.contains(status);
  final ready = {OrderStatus.readyForPickup, OrderStatus.delivered}.contains(status);
  return VendorOrder(
    id: 'id-$code',
    reference: 'AMS-7K2Q$code',
    status: status,
    statusReason: statusReason,
    locationName: locationName,
    note: note,
    customer: customer,
    recipient: recipient,
    lines: [
      OrderLine(productName: 'Riz au gras', options: const ['Sauce à part'], quantity: 2, lineTotal: cfa(5000)),
      OrderLine(productName: 'Jus de bissap', options: const [], quantity: 1, lineTotal: cfa(500)),
    ],
    subtotal: cfa(5500),
    placedAt: paidAt,
    paidAt: paidAt,
    acceptedAt: accepted ? noon.subtract(acceptedAgo ?? paidAgo) : null,
    preparationMinutes: accepted ? preparationMinutes : null,
    readyAt: ready ? noon.subtract(readyAgo) : null,
    deliveredAt: status == OrderStatus.delivered ? deliveredAt ?? noon : null,
    rejectedAt: status == OrderStatus.rejected ? noon : null,
    cancelledAt: status == OrderStatus.cancelled ? noon : null,
    respondBy: status == OrderStatus.placed ? paidAt.add(const Duration(minutes: 15)) : null,
    expediteRequested: expediteRequested,
  );
}
