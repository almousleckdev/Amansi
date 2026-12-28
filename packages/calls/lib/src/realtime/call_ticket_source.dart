import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_realtime/amansi_realtime.dart';

class CallTicketSource implements RealtimeTicketSource {
  CallTicketSource(this._chat);

  final ChatApi _chat;

  @override
  Future<RealtimeTicket> ticket() async {
    try {
      final ticket = await _chat.ticket();
      return RealtimeTicket(
        ticket: ticket.ticket,
        expiresInSeconds: ticket.expiresInSeconds,
        endpoint: ticket.endpoint,
      );
    } on ChatApiException catch (failure) {
      throw RealtimeTicketException(unauthorized: failure.status == 401);
    }
  }
}
