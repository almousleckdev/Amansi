import 'package:amansi_realtime/amansi_realtime.dart';

import '../data/chat_api.dart';
import '../models/chat_api_exception.dart';

class ChatTicketSource implements RealtimeTicketSource {
  const ChatTicketSource(this._api);

  final ChatApi _api;

  @override
  Future<RealtimeTicket> ticket() async {
    try {
      return await _api.ticket();
    } on ChatApiException catch (failure) {
      throw RealtimeTicketException(unauthorized: failure.isUnauthorized);
    }
  }
}
