import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the countdown shows minutes and seconds', () {
    expect(formatCountdown(const Duration(seconds: 48)), '00:48');
    expect(formatCountdown(const Duration(seconds: 5)), '00:05');
    expect(formatCountdown(Duration.zero), '00:00');
    expect(formatCountdown(const Duration(minutes: 1, seconds: 30)), '01:30');
  });
}
