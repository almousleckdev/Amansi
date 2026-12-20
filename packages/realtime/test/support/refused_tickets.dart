import 'package:amansi_realtime/amansi_realtime.dart';

class RefusedTickets implements RealtimeTicketSource {
  RefusedTickets({required this.unauthorized});

  final bool unauthorized;
  int asked = 0;

  @override
  Future<RealtimeTicket> ticket() async {
    asked++;
    throw RealtimeTicketException(unauthorized: unauthorized);
  }
}
