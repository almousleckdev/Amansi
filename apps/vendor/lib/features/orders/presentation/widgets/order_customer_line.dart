import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../data/order_customer.dart';

class OrderCustomerLine extends StatelessWidget {
  const OrderCustomerLine({super.key, required this.customer, this.action});

  final OrderCustomer customer;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AmansiSpacing.m),
    child: Row(
      children: [
        AmansiAvatar(imageUrl: customer.avatarUrl, size: 32, backgroundColor: AmansiColors.surfaceMuted),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Text(
            customer.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        ?action,
      ],
    ),
  );
}
