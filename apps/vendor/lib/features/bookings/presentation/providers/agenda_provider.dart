import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/booking_agenda.dart';
import 'agenda_controller.dart';

final agendaProvider = AsyncNotifierProvider.autoDispose<AgendaController, BookingAgenda?>(AgendaController.new);
