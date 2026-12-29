import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final orderProgressDisplayProvider = Provider<OrderProgressDisplay>((ref) => NativeOrderProgressDisplay());
