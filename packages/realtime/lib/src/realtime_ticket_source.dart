import 'realtime_ticket.dart';

abstract interface class RealtimeTicketSource {
  Future<RealtimeTicket> ticket();
}
