import 'day_figures.dart';

abstract interface class DayFiguresRepository {
  Future<DayFigures> salesOf(DateTime day);

  Future<double?> averageRating();
}
