import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/table_basket.dart';
import 'table_basket_controller.dart';

final tableBasketProvider = NotifierProvider.family<TableBasketController, TableBasket, String>(
  TableBasketController.new,
);
