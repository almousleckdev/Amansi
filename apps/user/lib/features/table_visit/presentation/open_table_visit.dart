import 'package:flutter/material.dart';

import 'screens/table_visit_screen.dart';

void openTableVisit(BuildContext context, String visitId) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TableVisitScreen(visitId: visitId)));
