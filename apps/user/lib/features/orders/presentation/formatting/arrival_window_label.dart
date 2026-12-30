import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../../data/arrival_window_dto.dart';

String arrivalWindowLabel(ArrivalWindowDto window, String localeName) =>
    '${clockLabel(window.earliest, localeName)}–${clockLabel(window.latest, localeName)}';
