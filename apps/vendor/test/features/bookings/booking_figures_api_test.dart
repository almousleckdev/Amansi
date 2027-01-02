import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/bookings/data/api_booking_repository.dart';
import 'package:vendor_app/features/money/data/report_period.dart';

void main() {
  test('reads the figures of the asked days, with no room size known', () async {
    final server = RecordingHttpAdapter();
    server.nextResponse = {
      'current': {'people': 50, 'arrived': 12, 'cancelled': 3, 'missed': 1},
      'weekdays': [
        for (var day = 1; day <= 7; day++) {'weekday': day, 'people': day == 6 ? 30 : day},
      ],
      'roomFilledPercent': null,
    };
    final figures = await ApiBookingRepository(
      server.client,
    ).figures(const ReportPeriod(from: '2026-12-01', to: '2026-12-29'));

    expect(server.path, '/api/v1/vendor/analytics/bookings');
    expect(server.queryParameters, {'from': '2026-12-01', 'to': '2026-12-29'});
    expect((figures.people, figures.arrived, figures.cancelled, figures.missed), (50, 12, 3, 1));
    expect((figures.busiestDay, figures.roomFilledPercent), (5, null));
  });
}
