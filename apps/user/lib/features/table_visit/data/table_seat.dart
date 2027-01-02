import 'join_request.dart';
import 'seat_state.dart';

class TableSeat {
  const TableSeat({required this.state, this.visitId, this.request});

  factory TableSeat.fromJson(Map<String, dynamic> json) => TableSeat(
    state: SeatState.parse(json['state'] as String),
    visitId: json['visitId'] as String?,
    request: switch (json['request']) {
      final Map<String, dynamic> request => JoinRequest.fromJson(request),
      _ => null,
    },
  );

  static const free = TableSeat(state: SeatState.free);

  final SeatState state;
  final String? visitId;
  final JoinRequest? request;
}
