import 'package:flutter/material.dart';

import '../data/vendor_order.dart';
import 'screens/order_details_screen.dart';

void openOrderDetails(BuildContext context, VendorOrder order) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrderDetailsScreen(order: order)));
