import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../application/table_link.dart';
import 'widgets/table_welcome_dialog.dart';

Route<bool> tableRoute(String code) => AmansiContentDialogRoute(builder: (_) => TableWelcomeDialog(code: code));

Route<bool>? tableRouteOf(RouteSettings settings) {
  final code = TableLink.codeIn(settings.name);
  return code == null ? null : tableRoute(code);
}
