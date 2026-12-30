import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'order_board.dart';
import 'order_board_controller.dart';

final orderBoardProvider = AsyncNotifierProvider.autoDispose<OrderBoardController, OrderBoard>(
  OrderBoardController.new,
);
