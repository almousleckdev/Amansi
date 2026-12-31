import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('basis points read as a percentage in the language of the reader', () {
    expect(percentLabel(2000, 'fr'), '20');
    expect(percentLabel(1250, 'fr'), '12,5');
    expect(percentLabel(1250, 'en'), '12.5');
    expect(percentLabel(1225, 'en'), '12.25');
  });
}
