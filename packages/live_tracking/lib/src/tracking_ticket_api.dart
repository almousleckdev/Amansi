import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_realtime/amansi_realtime.dart';

class TrackingTicketApi implements RealtimeTicketSource {
  const TrackingTicketApi(this._client, this._actor);

  final ApiClient _client;
  final ApiActor _actor;

  @override
  Future<RealtimeTicket> ticket() async {
    try {
      final response = await _client.post('${_actor.apiRoot}/delivery-tracking/ws-ticket');
      return RealtimeTicket.fromJson(response.data as Map<String, dynamic>);
    } on ApiException catch (error) {
      throw RealtimeTicketException(
        unauthorized: error.kind == ApiErrorKind.sessionExpired || error.kind == ApiErrorKind.invalidCredentials,
      );
    }
  }
}
