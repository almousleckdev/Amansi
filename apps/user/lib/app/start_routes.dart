import 'package:flutter/material.dart';

import '../features/table_visit/presentation/table_route.dart';
import 'session_gate.dart';

List<Route<Object?>> startRoutes(String link) => [
  MaterialPageRoute<void>(builder: (_) => const SessionGate()),
  ?tableRouteOf(RouteSettings(name: link)),
];
