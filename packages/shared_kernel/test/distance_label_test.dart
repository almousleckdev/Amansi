import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('short distances are in metres and longer ones in kilometres', () {
    expect(distanceLabel(850, 'fr'), '850 m');
    expect(distanceLabel(2440, 'fr'), '2,4 km');
    expect(distanceLabel(2440, 'en'), '2.4 km');
  });
}
