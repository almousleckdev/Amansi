import 'package:amansi_realtime/amansi_realtime.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_error_kind.dart';
import '../../../core/network/api_exception.dart';

class TrackingTicketApi implements RealtimeTicketSource {
  TrackingTicketApi(this._client);

  static const _path = '/api/v1/customer/delivery-tracking/ws-ticket';

  final ApiClient _client;

  @override
  Future<RealtimeTicket> ticket() async {
    try {
      final response = await _client.post(_path);
      return RealtimeTicket.fromJson(response.data as Map<String, dynamic>);
    } on ApiException catch (error) {
      throw RealtimeTicketException(
        unauthorized: error.kind == ApiErrorKind.sessionExpired || error.kind == ApiErrorKind.invalidCredentials,
      );
    }
  }
}
