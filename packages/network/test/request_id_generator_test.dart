import 'dart:math';

import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('request ids are version 4 UUIDs and do not repeat', () {
    final generator = RequestIdGenerator(Random(7));
    final ids = {for (var i = 0; i < 200; i++) generator.next()};

    expect(ids, hasLength(200));
    for (final id in ids) {
      expect(id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    }
  });
}
