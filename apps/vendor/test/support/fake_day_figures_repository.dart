import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/restaurant/data/day_figures.dart';
import 'package:vendor_app/features/restaurant/data/day_figures_repository.dart';

import 'test_menu.dart';

class FakeDayFiguresRepository implements DayFiguresRepository {
  DayFigures figures = DayFigures(sales: cfa(72500), orders: 18, averageOrder: cfa(4028));
  ApiException? salesFailure;
  final List<DateTime> days = [];

  @override
  Future<DayFigures> salesOf(DateTime day) async {
    days.add(day);
    if (salesFailure case final failure?) throw failure;
    return figures;
  }
}
