import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/open_table_visits_provider.dart';
import 'providers/table_visit_provider.dart';
import 'screens/table_visit_screen.dart';

void showTableVisit(BuildContext context, String visitId) {
  final navigator = Navigator.of(context);
  ProviderScope.containerOf(context, listen: false)
    ..invalidate(openTableVisitsProvider)
    ..invalidate(tableVisitProvider(visitId));
  unawaited(
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => TableVisitScreen(visitId: visitId)),
      (route) => route.isFirst,
    ),
  );
}
