import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../widgets/trouble_sheet.dart';

Future<void> showTroubleSheet(BuildContext context, {VoidCallback? onUseCode}) {
  return showAmansiModalSheet<void>(
    context: context,
    builder: (_) => TroubleSheet(onUseCode: onUseCode),
  );
}
