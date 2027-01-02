import 'package:user_app/features/booking/data/table_watch.dart';
import 'package:user_app/features/booking/data/table_watch_repository.dart';
import 'package:user_app/features/booking/data/table_watch_request.dart';

class FakeTableWatchRepository implements TableWatchRepository {
  List<TableWatch> watches = [];
  final List<TableWatchRequest> asked = [];
  final List<String> stopped = [];
  Exception? refusal;

  @override
  Future<List<TableWatch>> list() async => [...watches];

  @override
  Future<void> watch(TableWatchRequest request) async {
    if (refusal case final refusal?) throw refusal;
    asked.add(request);
    watches = [
      TableWatch(
        id: 'w-${asked.length}',
        locationId: request.locationId,
        businessName: 'Chez Fatou',
        day: request.day,
        partySize: request.partySize,
        from: request.from,
        until: request.until,
      ),
    ];
  }

  @override
  Future<void> stop(String watchId) async {
    stopped.add(watchId);
    watches = [
      for (final watch in watches)
        if (watch.id != watchId) watch,
    ];
  }
}
