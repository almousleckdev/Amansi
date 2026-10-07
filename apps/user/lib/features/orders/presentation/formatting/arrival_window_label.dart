import '../../data/arrival_window_dto.dart';
import 'clock_label.dart';

String arrivalWindowLabel(ArrivalWindowDto window, String localeName) =>
    '${clockLabel(window.earliest, localeName)}–${clockLabel(window.latest, localeName)}';
