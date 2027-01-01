import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/notifications/data/notification_switch.dart';
import 'package:user_app/features/notifications/data/notification_switch_repository.dart';

void main() {
  const paths = {
    NotificationSwitch.bookingReminders: '/api/v1/customer/booking-reminders',
    NotificationSwitch.restaurantNews: '/api/v1/customer/restaurant-news',
  };

  for (final MapEntry(key: which, value: path) in paths.entries) {
    test('$which is read and changed', () async {
      final adapter = RecordingHttpAdapter()..nextResponse = {'enabled': false};
      final repository = NotificationSwitchRepository(adapter.client);

      expect(await repository.isOn(which), isFalse);
      expect((adapter.method, adapter.path), ('GET', path));
      expect(await repository.change(which, enabled: false), isFalse);
      expect((adapter.method, adapter.path), ('PUT', path));
      expect(adapter.body, {'enabled': false});
    });
  }
}
